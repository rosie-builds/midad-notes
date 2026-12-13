import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/theme.dart';
import '../data/db.dart';
import '../data/models.dart';
import '../ink/page_painter.dart';
import '../ink/stroke.dart';

/// Renders PDF pages to PNG files. Android does the real work through
/// `android.graphics.pdf.PdfRenderer`; tests use a stub.
abstract class PdfRasterizer {
  Future<int> pageCount(String pdfPath);

  Future<String> renderPageToFile({
    required String pdfPath,
    required int index,
    required String outDir,
    int targetWidth = 1400,
  });
}

class ChannelPdfRasterizer implements PdfRasterizer {
  static const MethodChannel channel = MethodChannel('midad/pdf');

  @override
  Future<int> pageCount(String pdfPath) async {
    final count = await channel.invokeMethod<int>('pageCount', <String, Object?>{
      'path': pdfPath,
    });
    return count ?? 0;
  }

  @override
  Future<String> renderPageToFile({
    required String pdfPath,
    required int index,
    required String outDir,
    int targetWidth = 1400,
  }) async {
    final out = p.join(outDir, 'pdfpage_${index.toString().padLeft(3, '0')}.png');
    final result = await channel.invokeMethod<String>('renderPage', <String, Object?>{
      'path': pdfPath,
      'index': index,
      'out': out,
      'width': targetWidth,
    });
    return result ?? out;
  }
}

/// Offline stand-in used by tests: paints a plain page per PDF page.
class StubPdfRasterizer implements PdfRasterizer {
  StubPdfRasterizer({this.pages = 2});
  final int pages;

  @override
  Future<int> pageCount(String pdfPath) async => pages;

  @override
  Future<String> renderPageToFile({
    required String pdfPath,
    required int index,
    required String outDir,
    int targetWidth = 1400,
  }) async {
    await Directory(outDir).create(recursive: true);
    final out = p.join(outDir, 'stub_$index.png');
    final bytes = await renderPagePng(
      NotePage(notebookId: 0, index: index, template: 'blank'),
      MidadPalette.light,
      scale: 0.6,
    );
    await File(out).writeAsBytes(bytes);
    return out;
  }
}

class PdfService {
  PdfService({required this.repo, required this.rasterizer, required this.storageDir});

  final NotesRepository repo;
  final PdfRasterizer rasterizer;
  final String storageDir;

  /// Copies a chosen PDF into app storage, rasterises every page and creates a
  /// notebook whose pages carry those renders as backgrounds.
  Future<int?> importPdf({
    required String sourcePath,
    required String displayName,
    int? folderId,
    Color cover = const Color(0xFF8C3B3B),
    void Function(int done, int total)? onProgress,
  }) async {
    final count = await rasterizer.pageCount(sourcePath);
    if (count <= 0) return null;
    final dir = Directory(p.join(storageDir, 'pdf'));
    await dir.create(recursive: true);
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final copied = p.join(dir.path, '${stamp}_${p.basename(sourcePath)}');
    await File(sourcePath).copy(copied);
    final images = <String>[];
    for (var i = 0; i < count; i++) {
      images.add(await rasterizer.renderPageToFile(
        pdfPath: copied,
        index: i,
        outDir: dir.path,
      ));
      onProgress?.call(i + 1, count);
    }
    final title = p.basenameWithoutExtension(displayName);
    return repo.createNotebook(
      title: title,
      template: 'blank',
      kind: 'pdf',
      sourcePdf: copied,
      bgImages: images,
      folderId: folderId,
      cover: cover,
    );
  }
}

/// Rasterises a page in page units times [scale].
Future<Uint8List> renderPagePng(
  NotePage page,
  MidadPalette palette, {
  double scale = 1.6,
  ui.Image? bg,
}) async {
  final width = (kPageSize.width * scale).round();
  final height = (kPageSize.height * scale).round();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  PagePainter(page: page, palette: palette, bgImage: bg)
      .paint(canvas, Size(width.toDouble(), height.toDouble()));
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  picture.dispose();
  image.dispose();
  return data!.buffer.asUint8List();
}

/// Builds a PDF from the notebook's pages, ink included.
Future<Uint8List> exportNotebookPdf(
  List<NotePage> pages,
  MidadPalette palette, {
  String? title,
  Future<ui.Image?> Function(NotePage page)? bgLoader,
}) async {
  final doc = pw.Document(title: title, creator: 'Midad');
  for (final page in pages) {
    final bg = bgLoader == null ? null : await bgLoader(page);
    final png = await renderPagePng(page, palette, scale: 1.5, bg: bg);
    final image = pw.MemoryImage(png);
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (context) => pw.Image(image, fit: pw.BoxFit.cover),
      ),
    );
  }
  return doc.save();
}
