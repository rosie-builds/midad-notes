import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Where Midad keeps PDFs and renders. Falls back to a temp dir when the
/// platform channel is not available (tests).
class AppDirs {
  static String? _support;

  static Future<String> support() async {
    if (_support != null) return _support!;
    try {
      final dir = await getApplicationSupportDirectory();
      _support = dir.path;
    } catch (_) {
      _support = Directory.systemTemp.createTempSync('midad').path;
    }
    final d = Directory(_support!);
    if (!d.existsSync()) d.createSync(recursive: true);
    return _support!;
  }
}
