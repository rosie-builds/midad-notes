import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/strings.dart';
import 'core/theme.dart';
import 'data/db.dart';
import 'ui/library_screen.dart';

/// Persisted, app-wide preferences. Arabic is the default language.
class AppSettings extends ChangeNotifier {
  AppSettings({required NotesRepository repo}) : _repo = repo;

  final NotesRepository _repo;

  Locale _locale = const Locale('ar');
  ThemeMode _themeMode = ThemeMode.light;
  bool _pressureWidth = true;
  String _defaultTemplate = 'lined';

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get pressureWidth => _pressureWidth;
  String get defaultTemplate => _defaultTemplate;
  L get l => L.ofLocale(_locale);

  Future<void> load() async {
    final lang = await _repo.getSetting('locale');
    if (lang == 'en' || lang == 'ar') _locale = Locale(lang!);
    final theme = await _repo.getSetting('theme');
    _themeMode = switch (theme) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
    final pressure = await _repo.getSetting('pressure');
    if (pressure != null) _pressureWidth = pressure == '1';
    final template = await _repo.getSetting('template');
    if (template != null) _defaultTemplate = template;
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (locale == _locale) return;
    _locale = locale;
    notifyListeners();
    await _repo.setSetting('locale', locale.languageCode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _repo.setSetting('theme', switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    });
  }

  Future<void> setPressureWidth(bool value) async {
    _pressureWidth = value;
    notifyListeners();
    await _repo.setSetting('pressure', value ? '1' : '0');
  }

  Future<void> setDefaultTemplate(String template) async {
    _defaultTemplate = template;
    notifyListeners();
    await _repo.setSetting('template', template);
  }
}

class AppScope extends InheritedNotifier<AppSettings> {
  const AppScope({super.key, required AppSettings settings, required super.child})
      : super(notifier: settings);

  static AppSettings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope missing above this widget');
    return scope!.notifier!;
  }

  static AppSettings read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope missing above this widget');
    return scope!.notifier!;
  }
}

class MidadApp extends StatelessWidget {
  const MidadApp({super.key, required this.repo, required this.settings});

  final NotesRepository repo;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      settings: settings,
      child: AnimatedBuilder(
        animation: settings,
        builder: (context, _) {
          return MaterialApp(
            title: 'Midad · مداد',
            debugShowCheckedModeBanner: false,
            locale: settings.locale,
            supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: MidadTheme.build(Brightness.light),
            darkTheme: MidadTheme.build(Brightness.dark),
            themeMode: settings.themeMode,
            builder: (context, child) {
              // Keep text scaling sane on phones set to very large fonts.
              final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(scale.clamp(1.0, 1.15)),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: LibraryScreen(repo: repo),
          );
        },
      ),
    );
  }
}
