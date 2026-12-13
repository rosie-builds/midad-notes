import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the bundled Arabic/Latin fonts so tests and screenshots render the
/// real typography instead of a fallback.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadFile('ElMessiri', 'assets/fonts/ElMessiriVar.ttf');
  await _loadFamily('Inter', const <String>['Regular', 'Medium', 'SemiBold', 'Bold']);
  await _loadMaterialIcons();
  await testMain();
}

/// Test-only: load MaterialIcons from the Flutter SDK so screenshots show
/// real icons instead of empty boxes.
Future<void> _loadMaterialIcons() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final file = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (!file.existsSync()) return;
  final loader = FontLoader('MaterialIcons')
    ..addFont(Future<ByteData>.value(ByteData.view(file.readAsBytesSync().buffer)));
  await loader.load();
}

Future<void> _loadFile(String family, String path) async {
  final loader = FontLoader(family);
  loader.addFont(Future<ByteData>.value(ByteData.view(File(path).readAsBytesSync().buffer)));
  await loader.load();
}

Future<void> _loadFamily(String family, List<String> weights) async {
  final loader = FontLoader(family);
  for (final weight in weights) {
    final file = File('assets/fonts/$family-$weight.ttf');
    if (!file.existsSync()) continue;
    final bytes = file.readAsBytesSync();
    loader.addFont(Future<ByteData>.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}
