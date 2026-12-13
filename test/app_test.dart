import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:midad/ink/stroke.dart';
import 'package:midad/ui/editor_canvas.dart';

import 'support.dart';

void main() {
  testWidgets('library lists seeded notebooks and opens the editor', (tester) async {
    final repo = await openRepo(tester);
    await pumpApp(tester, repo);

    expect(find.text('المكتبة'), findsOneWidget);
    expect(find.text('محاضرة الأحياء — الخلية'), findsWidgets);
    expect(find.text('أفكار التطبيقات'), findsWidgets);
    expect(find.text('خطة الأسبوع'), findsWidgets);
    expect(find.text('دراسة'), findsWidgets);

    await tester.tap(find.text('محاضرة الأحياء — الخلية').last);
    await settle(tester, rounds: 12);

    expect(find.byType(InkSurface), findsOneWidget);
    expect(find.textContaining('صفحة 1 من 3'), findsOneWidget);
    await closeRepo(tester, repo);
  });

  testWidgets('drawing stores ink in SQLite and undo takes it back', (tester) async {
    final repo = await openRepo(tester);
    await pumpApp(tester, repo);
    await tester.tap(find.text('أفكار التطبيقات').last);
    await settle(tester, rounds: 12);

    final notebook = (await tester.runAsync(() => repo.notebooks()))!
        .firstWhere((n) => n.title == 'أفكار التطبيقات');
    final page = (await tester.runAsync(() => repo.pages(notebook.id!)))!.first;
    final before = (await tester.runAsync(() => repo.strokes(page.id!)))!.length;

    final rect = tester.getRect(find.byType(InkSurface));
    await drawStroke(tester, rect.center - const Offset(70, 120));

    final after = (await tester.runAsync(() => repo.strokes(page.id!)))!;
    expect(after.length, before + 1);
    expect(after.last.tool, 'pen');
    expect(after.last.points.length, greaterThan(3));

    await tester.tap(find.byTooltip('تراجع'));
    await settle(tester, rounds: 6);
    final undone = (await tester.runAsync(() => repo.strokes(page.id!)))!;
    expect(undone.length, before);
    await closeRepo(tester, repo);
  });

  testWidgets('pen shelf changes tool, colour and size', (tester) async {
    final repo = await openRepo(tester);
    await pumpApp(tester, repo);
    await tester.tap(find.text('خطة الأسبوع').last);
    await settle(tester, rounds: 12);

    await tester.tap(find.byKey(const Key('dock-shelf')));
    await settle(tester, rounds: 6);
    expect(find.text('الألوان'), findsOneWidget);
    expect(find.text('الحجم'), findsOneWidget);

    await tester.tap(find.text('تظليل'));
    await settle(tester, rounds: 4);
    expect(find.text('الشفافية'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.check_rounded));
    await settle(tester, rounds: 4);
    expect(find.text('الألوان'), findsNothing);

    // Highlighter ink lands with the highlighter tool.
    final rect = tester.getRect(find.byType(InkSurface));
    await drawStroke(tester, rect.center - const Offset(80, 60), step: const Offset(16, 0), points: 10);
    final notebook = (await tester.runAsync(() => repo.notebooks()))!
        .firstWhere((n) => n.title == 'خطة الأسبوع');
    final page = (await tester.runAsync(() => repo.pages(notebook.id!)))!.first;
    final strokes = (await tester.runAsync(() => repo.strokes(page.id!)))!;
    expect(strokes.where((s) => s.tool == 'highlighter'), isNotEmpty);
    await closeRepo(tester, repo);
  });

  testWidgets('search finds notebooks by tag and title', (tester) async {
    final repo = await openRepo(tester);
    await pumpApp(tester, repo);

    await tester.tap(find.byKey(const Key('open-search')));
    await settle(tester, rounds: 6);
    await tester.enterText(find.byType(TextField).first, 'أحياء');
    await settle(tester, rounds: 10);
    expect(find.text('محاضرة الأحياء — الخلية'), findsWidgets);
    await closeRepo(tester, repo);
  });

  testWidgets('language switch flips the whole app to English and LTR', (tester) async {
    final repo = await openRepo(tester);
    await pumpApp(tester, repo);
    expect(find.text('المكتبة'), findsOneWidget);

    await tester.tap(find.byKey(const Key('open-settings')));
    await settle(tester, rounds: 6);
    await tester.tap(find.text('الإنجليزية'));
    await settle(tester, rounds: 8);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
    await settle(tester, rounds: 8);
    expect(find.text('Library'), findsOneWidget);
    final direction = Directionality.of(tester.element(find.text('Library')));
    expect(direction, TextDirection.ltr);
    await closeRepo(tester, repo);
  });

  testWidgets('new notebook sheet creates a notebook with the chosen paper', (tester) async {
    final repo = await openRepo(tester, seed: false);
    await pumpApp(tester, repo);
    expect(find.text('لا دفاتر بعد'), findsOneWidget);

    await tester.tap(find.text('دفتر جديد').last);
    await settle(tester, rounds: 8);
    await tester.enterText(find.byType(TextField).first, 'دفتر الاختبار');
    await tester.tap(find.text('مربعات'));
    await settle(tester, rounds: 2);
    await tester.tap(find.text('إنشاء'));
    await settle(tester, rounds: 14);

    final notebooks = (await tester.runAsync(() => repo.notebooks()))!;
    expect(notebooks.length, 1);
    expect(notebooks.first.title, 'دفتر الاختبار');
    expect(notebooks.first.template, 'grid');
    await closeRepo(tester, repo);
  });

  testWidgets('eraser removes a stroke from the database', (tester) async {
    final repo = await openRepo(tester);
    await pumpApp(tester, repo);
    await tester.tap(find.text('خطة الأسبوع').last);
    await settle(tester, rounds: 12);

    final rect = tester.getRect(find.byType(InkSurface));
    await drawStroke(tester, rect.center - const Offset(60, 60), step: const Offset(10, 0), points: 12);

    final notebook = (await tester.runAsync(() => repo.notebooks()))!
        .firstWhere((n) => n.title == 'خطة الأسبوع');
    final page = (await tester.runAsync(() => repo.pages(notebook.id!)))!.first;
    final before = (await tester.runAsync(() => repo.strokes(page.id!)))!.length;

    await tester.tap(find.byKey(const Key('dock-eraser')));
    await settle(tester, rounds: 2);
    await drawStroke(tester, rect.center - const Offset(60, 60), step: const Offset(10, 0), points: 12);

    final after = (await tester.runAsync(() => repo.strokes(page.id!)))!;
    expect(after.length, lessThan(before));
    await closeRepo(tester, repo);
  });

  testWidgets('ink survives leaving and reopening the notebook', (tester) async {
    final repo = await openRepo(tester);
    await pumpApp(tester, repo);
    await tester.tap(find.text('أفكار التطبيقات').last);
    await settle(tester, rounds: 12);
    final rect = tester.getRect(find.byType(InkSurface));
    await drawStroke(tester, rect.center, step: const Offset(9, 9), points: 10);

    await tester.tap(find.byTooltip('إغلاق'));
    await settle(tester, rounds: 10);
    await tester.tap(find.text('أفكار التطبيقات').last);
    await settle(tester, rounds: 12);

    final notebook = (await tester.runAsync(() => repo.notebooks()))!
        .firstWhere((n) => n.title == 'أفكار التطبيقات');
    final page = (await tester.runAsync(() => repo.pages(notebook.id!)))!.first;
    final strokes = (await tester.runAsync(() => repo.strokes(page.id!)))!;
    expect(strokes, isNotEmpty);
    expect(find.byType(InkSurface), findsOneWidget);
    await closeRepo(tester, repo);
  });
}
