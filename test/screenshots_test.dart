import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:midad/pdf/pdf_service.dart';
import 'package:midad/ui/editor_canvas.dart';

import 'support.dart';

/// Writes a pixel-accurate PNG of the app exactly as it is on screen.
Future<void> capture(WidgetTester tester, String name) async {
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(kShotKey));
    final image = await boundary.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('docs/screenshots/$name.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(data!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  testWidgets('01 library', (tester) async {
    final repo = await openRepo(tester);
    await pumpApp(tester, repo);
    await capture(tester, '01-library');
    await closeRepo(tester, repo);
  });

  testWidgets('02 editor with fresh ink', (tester) async {
    final repo = await openRepo(tester);
    await pumpApp(tester, repo);
    await tester.tap(find.text('أفكار التطبيقات').last);
    await settle(tester, rounds: 12);
    final rect = tester.getRect(find.byType(InkSurface));
    await drawStroke(tester, rect.center - const Offset(80, 150), step: const Offset(13, -3), points: 18);
    await drawStroke(tester, rect.center - const Offset(60, 40), step: const Offset(15, 4), points: 14);
    await capture(tester, '02-editor');
    await closeRepo(tester, repo);
  });

  testWidgets('03 pen shelf', (tester) async {
    final repo = await openRepo(tester);
    await pumpApp(tester, repo);
    await tester.tap(find.text('محاضرة الأحياء — الخلية').last);
    await settle(tester, rounds: 12);
    await tester.tap(find.byKey(const Key('dock-shelf')));
    await settle(tester, rounds: 6);
    await capture(tester, '03-pen-shelf');
    await closeRepo(tester, repo);
  });

  testWidgets('04 search', (tester) async {
    final repo = await openRepo(tester);
    await pumpApp(tester, repo);
    await tester.tap(find.byKey(const Key('open-search')));
    await settle(tester, rounds: 6);
    await tester.enterText(find.byType(TextField).first, 'أحياء');
    await settle(tester, rounds: 10);
    await capture(tester, '04-search');
    await closeRepo(tester, repo);
  });

  testWidgets('05 new notebook sheet', (tester) async {
    final repo = await openRepo(tester);
    await pumpApp(tester, repo);
    await tester.tap(find.text('دفتر جديد').last);
    await settle(tester, rounds: 8);
    await capture(tester, '05-new-notebook');
    await closeRepo(tester, repo);
  });

  testWidgets('06 dark library', (tester) async {
    final repo = await openRepo(tester);
    final settings = await pumpApp(tester, repo);
    await tester.tap(find.byKey(const Key('open-settings')));
    await settle(tester, rounds: 6);
    await tester.tap(find.text('داكن'));
    await settle(tester, rounds: 8);
    await capture(tester, '06-settings-dark');
    await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
    await settle(tester, rounds: 10);
    await capture(tester, '07-library-dark');
    expect(settings.themeMode, ThemeMode.dark);
    await closeRepo(tester, repo);
  });

  testWidgets('08 english library', (tester) async {
    final repo = await openRepo(tester);
    await pumpApp(tester, repo);
    await tester.tap(find.byKey(const Key('open-settings')));
    await settle(tester, rounds: 6);
    await tester.tap(find.text('الإنجليزية'));
    await settle(tester, rounds: 8);
    await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
    await settle(tester, rounds: 10);
    await capture(tester, '08-library-english');
    await closeRepo(tester, repo);
  });

  testWidgets('09 pdf annotation', (tester) async {
    final repo = await openRepo(tester);
    await tester.runAsync(() async {
      final dir = await Directory.systemTemp.createTemp('midad_pdf_shot');
      final source = File('${dir.path}/lecture.pdf');
      await source.writeAsBytes(<int>[...'%PDF-1.4\n'.codeUnits]);
      final service = PdfService(
        repo: repo,
        rasterizer: StubPdfRasterizer(pages: 2),
        storageDir: dir.path,
      );
      await service.importPdf(sourcePath: source.path, displayName: 'محاضرة الفيزياء.pdf');
    });
    await pumpApp(tester, repo);
    await tester.tap(find.text('محاضرة الفيزياء').last);
    await settle(tester, rounds: 14);

    // Highlight a line of the page, then write a margin note with the pen.
    await tester.tap(find.byKey(const Key('dock-highlighter')));
    await settle(tester, rounds: 2);
    final rect = tester.getRect(find.byType(InkSurface));
    await drawStroke(tester, rect.center - const Offset(60, 90), step: const Offset(18, 0), points: 12);
    await tester.tap(find.byKey(const Key('dock-pen')));
    await settle(tester, rounds: 2);
    await drawStroke(tester, rect.center + const Offset(20, 120), step: const Offset(12, -2), points: 14);
    await capture(tester, '09-pdf-annotation');
    await closeRepo(tester, repo);
  });

  testWidgets('10 editor zoomed page rail', (tester) async {
    final repo = await openRepo(tester);
    await pumpApp(tester, repo);
    await tester.tap(find.text('محاضرة الأحياء — الخلية').last);
    await settle(tester, rounds: 12);
    final rect = tester.getRect(find.byType(InkSurface));
    await drawStroke(tester, rect.center - const Offset(40, 0), step: const Offset(10, 8), points: 14);
    await capture(tester, '10-editor-biology');
    await closeRepo(tester, repo);
  });
}
