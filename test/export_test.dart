import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:midad/core/theme.dart';
import 'package:midad/data/models.dart';
import 'package:midad/ink/stroke.dart';
import 'package:midad/pdf/pdf_service.dart';

void main() {
  final page = NotePage(
    notebookId: 1,
    index: 0,
    template: 'lined',
    textBlocks: const <TextBlock>[TextBlock(text: 'مداد', x: 100, y: 100)],
    strokes: <Stroke>[
      Stroke(
        tool: 'pen',
        color: const Color(0xFF1B1A17),
        width: 4,
        opacity: 1,
        points: const <InkPoint>[
          InkPoint(100, 300, 0.4),
          InkPoint(300, 380, 0.9),
          InkPoint(500, 320, 0.6),
        ],
      ),
    ],
  );

  testWidgets('a page rasterises to a real PNG', (tester) async {
    final bytes = (await tester.runAsync(() => renderPagePng(page, MidadPalette.light, scale: 1)))!;
    expect(bytes.length, greaterThan(1000));
    expect(bytes.sublist(0, 8), <int>[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  });

  testWidgets('a notebook exports as a multi-page PDF', (tester) async {
    final bytes = (await tester.runAsync(
      () => exportNotebookPdf(
        <NotePage>[page, page.copyWith(index: 1)],
        MidadPalette.light,
        title: 'دفتر',
      ),
    ))!;
    expect(bytes.length, greaterThan(2000));
    expect(String.fromCharCodes(bytes.sublist(0, 5)), '%PDF-');
  });
}
