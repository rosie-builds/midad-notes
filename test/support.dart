import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:midad/app.dart';
import 'package:midad/data/db.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Opens a fresh, seeded repository on a temp database file.
Future<NotesRepository> openTestRepo({bool seed = true}) async {
  sqfliteFfiInit();
  final dir = await Directory.systemTemp.createTemp('midad_test');
  return NotesRepository.open(
    path: '${dir.path}/midad.db',
    factory: databaseFactoryFfiNoIsolate,
    seed: seed,
  );
}

/// Opens a test repository from inside a widget test (real IO needs runAsync).
Future<NotesRepository> openRepo(WidgetTester tester, {bool seed = true}) async {
  final repo = await tester.runAsync(() => openTestRepo(seed: seed));
  return repo!;
}

/// Closes a test repository from inside a widget test.
Future<void> closeRepo(WidgetTester tester, NotesRepository repo) async {
  await tester.runAsync(() => repo.close());
}

/// Root key used to grab pixel-accurate screenshots of the running app.
const Key kShotKey = Key('midad-shot-root');

/// Pumps the real app at phone size and lets the async database reads land.
Future<AppSettings> pumpApp(
  WidgetTester tester,
  NotesRepository repo, {
  Size size = const Size(1080, 2400),
  double dpr = 3.0,
  int rounds = 8,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.reset);
  final settings = AppSettings(repo: repo);
  await tester.runAsync(() => settings.load());
  await tester.pumpWidget(RepaintBoundary(key: kShotKey, child: MidadApp(repo: repo, settings: settings)));
  await settle(tester, rounds: rounds);
  return settings;
}

/// Runs real async work (sqflite ffi, file IO) and rebuilds the tree.
Future<void> settle(WidgetTester tester, {int rounds = 8}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
    await tester.pump(const Duration(milliseconds: 40));
  }
}


/// Taps a notebook (shelf card or continue card) and waits for the editor.
/// Scrolls it into view first: the third card sits below the fold on a phone.
Future<void> openNotebook(WidgetTester tester, String title) async {
  final finder = find.text(title).last;
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester, rounds: 14);
}

Future<void> drawStroke(
  WidgetTester tester,
  Offset start, {
  Offset step = const Offset(14, 6),
  int points = 12,
  bool stylus = true,
}) async {
  final gesture = await tester.startGesture(
    start,
    kind: stylus ? PointerDeviceKind.stylus : PointerDeviceKind.touch,
  );
  for (var i = 1; i <= points; i++) {
    final t = i / points;
    final arc = math.sin(t * math.pi * 2.4) * 7;
    await gesture.moveTo(start + step * i.toDouble() + Offset(0, arc));
    await tester.pump(const Duration(milliseconds: 12));
  }
  await gesture.up();
  await settle(tester, rounds: 4);
}
