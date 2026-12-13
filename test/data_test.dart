import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:midad/data/db.dart';
import 'package:midad/data/models.dart';
import 'package:midad/ink/stroke.dart';
import 'package:midad/pdf/pdf_service.dart';

import 'support.dart';

void main() {
  late NotesRepository repo;

  setUp(() async {
    repo = await openTestRepo();
  });

  tearDown(() async {
    await repo.close();
  });

  test('first run seeds notebooks, folders and tags', () async {
    final notebooks = await repo.notebooks();
    expect(notebooks.length, 3);
    expect(notebooks.map((n) => n.title), contains('محاضرة الأحياء — الخلية'));

    final folders = await repo.folders();
    expect(folders.map((f) => f.name), containsAll(<String>['دراسة', 'شغل']));

    final tags = await repo.tags();
    expect(tags.map((t) => t.name), containsAll(<String>['أحياء', 'امتحان']));

    final first = notebooks.firstWhere((n) => n.title.contains('الأحياء'));
    expect(first.pageCount, 3);
    expect(first.folderName, 'دراسة');

    final page = await repo.firstPageWithInk(first.id!);
    expect(page, isNotNull);
    expect(page!.strokes, isNotEmpty);
    expect(page.strokes.any((s) => s.tool == 'highlighter'), isTrue);
  });

  test('notebook creation writes its pages and page count', () async {
    final id = await repo.createNotebook(title: 'تجربة', template: 'grid', pageCount: 3);
    final notebook = await repo.notebook(id);
    expect(notebook!.title, 'تجربة');
    expect(notebook.pageCount, 3);
    expect(notebook.template, 'grid');

    final pages = await repo.pages(id);
    expect(pages.length, 3);
    expect(pages.map((p) => p.index), <int>[0, 1, 2]);
  });

  test('adding and deleting pages keeps indexes contiguous', () async {
    final id = await repo.createNotebook(title: 'صفحات', pageCount: 2);
    await repo.addPage(id, template: 'dotted');
    var pages = await repo.pages(id);
    expect(pages.length, 3);
    expect(pages.last.template, 'dotted');

    await repo.deletePage(pages[1].id!);
    pages = await repo.pages(id);
    expect(pages.length, 2);
    expect(pages.map((p) => p.index), <int>[0, 1]);
  });

  test('strokes round-trip with pressure', () async {
    final id = await repo.createNotebook(title: 'حبر', pageCount: 1);
    final page = (await repo.pages(id)).first;
    final stroke = Stroke(
      tool: 'pen',
      color: const Color(0xFF2E3D5C),
      width: 3.4,
      opacity: 1,
      points: const <InkPoint>[
        InkPoint(10, 20, 0.3),
        InkPoint(30.5, 44.25, 0.8),
        InkPoint(60, 90, 1),
      ],
    );
    final saved = await repo.insertStroke(page.id!, stroke);
    expect(saved.id, isNotNull);

    final loaded = await repo.strokes(page.id!);
    expect(loaded.length, 1);
    expect(loaded.first.color.toARGB32(), stroke.color.toARGB32());
    expect(loaded.first.points.length, 3);
    expect(loaded.first.points[1].x, closeTo(30.5, 0.1));
    expect(loaded.first.points[1].pressure, closeTo(0.8, 0.01));

    await repo.deleteStroke(saved.id!);
    expect(await repo.strokes(page.id!), isEmpty);
  });

  test('text blocks are stored and searchable', () async {
    final id = await repo.createNotebook(title: 'ملاحظات', pageCount: 1);
    final page = (await repo.pages(id)).first;
    await repo.updatePageText(page.id!, const <TextBlock>[
      TextBlock(text: 'موعد الاجتماع يوم الخميس', x: 100, y: 200, size: 28),
    ]);

    final reloaded = await repo.page(page.id!);
    expect(reloaded!.textBlocks.single.text, contains('الاجتماع'));

    final hits = await repo.search('الاجتماع');
    expect(hits, isNotEmpty);
    expect(hits.first.notebook.id, id);
    expect(hits.first.snippet, contains('الاجتماع'));
  });

  test('search matches titles, tags and folders', () async {
    final folderId = await repo.createFolder('عملاء', color: const Color(0xFF3D5A46));
    final id = await repo.createNotebook(title: 'عقد ٢٠٢٧', folderId: folderId);
    await repo.setNotebookTags(id, <String>['عقود', 'مهم']);

    expect((await repo.search('عقد')).map((h) => h.notebook.id), contains(id));
    expect((await repo.search('عقود')).map((h) => h.notebook.id), contains(id));
    expect((await repo.search('عملاء')).map((h) => h.notebook.id), contains(id));
    expect(await repo.search('لا يوجد'), isEmpty);
  });

  test('deleting a notebook removes its pages and ink', () async {
    final id = await repo.createNotebook(title: 'مؤقت', pageCount: 2);
    final page = (await repo.pages(id)).first;
    await repo.insertStroke(
      page.id!,
      Stroke(
        tool: 'pen',
        color: const Color(0xFF000000),
        width: 2,
        opacity: 1,
        points: const <InkPoint>[InkPoint(1, 1, 0.5), InkPoint(9, 9, 0.5)],
      ),
    );
    final before = (await repo.database.rawQuery('SELECT COUNT(*) AS c FROM strokes')).first['c'] as int;
    expect(before, greaterThan(0));

    await repo.deleteNotebook(id);

    expect(await repo.notebook(id), isNull);
    expect(await repo.pages(id), isEmpty);
    final after = (await repo.database.rawQuery('SELECT COUNT(*) AS c FROM strokes')).first['c'] as int;
    // Only this notebook's ink goes: the seeded notebooks keep theirs.
    expect(after, before - 1);
  });

  test('pinned notebooks sort first', () async {
    final all = await repo.notebooks();
    final target = all.last;
    await repo.updateNotebook(target.copyWith(pinned: true));
    final sorted = await repo.notebooks();
    expect(sorted.first.id, target.id);
    expect(sorted.first.pinned, isTrue);
  });

  test('settings persist', () async {
    expect(await repo.getSetting('locale'), isNull);
    await repo.setSetting('locale', 'en');
    expect(await repo.getSetting('locale'), 'en');
  });

  test('PDF import rasterises every page into a notebook', () async {
    final dir = await Directory.systemTemp.createTemp('midad_pdf');
    final source = File('${dir.path}/sample.pdf');
    await source.writeAsBytes(_minimalPdf());
    final service = PdfService(
      repo: repo,
      rasterizer: StubPdfRasterizer(pages: 3),
      storageDir: dir.path,
    );
    final id = await service.importPdf(sourcePath: source.path, displayName: 'sample.pdf');
    expect(id, isNotNull);
    final notebook = await repo.notebook(id!);
    expect(notebook!.kind, 'pdf');
    expect(notebook.title, 'sample');
    final pages = await repo.pages(id);
    expect(pages.length, 3);
    expect(pages.every((p) => p.isPdfPage), isTrue);
    expect(File(pages.first.bgImage!).existsSync(), isTrue);
  });
}

List<int> _minimalPdf() => <int>[
      ...'%PDF-1.4\n1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n'.codeUnits,
      ...'2 0 obj<</Type/Pages/Count 0/Kids[]>>endobj\n'.codeUnits,
      ...'trailer<</Root 1 0 R>>\n%%EOF\n'.codeUnits,
    ];
