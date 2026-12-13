import 'package:flutter/material.dart';

import 'app.dart';
import 'data/db.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = await NotesRepository.open();
  final settings = AppSettings(repo: repo);
  await settings.load();
  runApp(MidadApp(repo: repo, settings: settings));
}
