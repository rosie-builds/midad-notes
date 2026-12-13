import 'dart:io';

import 'package:flutter/material.dart';

import '../app.dart';
import '../core/app_dirs.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../data/db.dart';
import 'widgets/midad_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.repo});
  final NotesRepository repo;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _storage = '…';

  @override
  void initState() {
    super.initState();
    _measure();
  }

  Future<void> _measure() async {
    try {
      final dir = Directory(await AppDirs.support());
      var bytes = 0;
      if (dir.existsSync()) {
        for (final entity in dir.listSync(recursive: true)) {
          if (entity is File) bytes += entity.lengthSync();
        }
      }
      if (!mounted) return;
      setState(() {
        _storage = bytes > 1024 * 1024
            ? '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB'
            : '${(bytes / 1024).toStringAsFixed(0)} KB';
      });
    } catch (_) {
      if (mounted) setState(() => _storage = '—');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = MidadPalette.of(context);
    final settings = AppScope.of(context);
    return Scaffold(
      backgroundColor: p.desk,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(l.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: <Widget>[
          _Card(
            title: l.appearance,
            child: _Segmented<ThemeMode>(
              value: settings.themeMode,
              options: <ThemeMode, String>{
                ThemeMode.light: l.themeLight,
                ThemeMode.dark: l.themeDark,
                ThemeMode.system: l.themeSystem,
              },
              onChanged: settings.setThemeMode,
            ),
          ),
          const SizedBox(height: 14),
          _Card(
            title: l.language,
            child: _Segmented<String>(
              value: settings.locale.languageCode,
              options: <String, String>{'ar': l.arabic, 'en': l.english},
              onChanged: (code) => settings.setLocale(Locale(code)),
            ),
          ),
          const SizedBox(height: 14),
          _Card(
            title: l.writing,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l.defaultTemplate, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final t in const <String>['lined', 'grid', 'dotted', 'blank'])
                      MidadChip(
                        label: l.template(t),
                        selected: settings.defaultTemplate == t,
                        onTap: () => settings.setDefaultTemplate(t),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(l.pressureWidth,
                                style: Theme.of(context).textTheme.bodyLarge),
                            const SizedBox(height: 2),
                            Text(l.pressureWidthHint,
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Switch(
                        value: settings.pressureWidth,
                        onChanged: settings.setPressureWidth,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Card(
            title: l.data,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(l.storageUsed, style: Theme.of(context).textTheme.bodyMedium),
                    const Spacer(),
                    NumText(_storage, size: 13, color: p.ink),
                  ],
                ),
                const SizedBox(height: 10),
                Text(l.localOnly, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Card(
            title: l.about,
            child: Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: p.accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.edit_rounded, size: 20, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('مداد · Midad', style: Theme.of(context).textTheme.titleMedium),
                    Text(l.madeWithInk, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                const Spacer(),
                const NumText('v1.0.0', size: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          OverlineText(title.toUpperCase()),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _Segmented<T> extends StatelessWidget {
  const _Segmented({required this.value, required this.options, required this.onChanged});

  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.surfaceAlt,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          for (final entry in options.entries)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(entry.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: entry.key == value ? p.ink : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Center(
                    child: Text(
                      entry.value,
                      style: TextStyle(
                        fontFamily: MidadTheme.arabicFont,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: entry.key == value ? p.desk : p.inkSoft,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
