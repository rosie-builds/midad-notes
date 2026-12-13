import 'package:flutter/material.dart';

/// Midad palette: warm paper, deep ink, one vermillion "seal" accent.
@immutable
class MidadPalette extends ThemeExtension<MidadPalette> {
  const MidadPalette({
    required this.dark,
    required this.desk,
    required this.deskTop,
    required this.surface,
    required this.surfaceAlt,
    required this.page,
    required this.ink,
    required this.inkSoft,
    required this.line,
    required this.accent,
    required this.accentSoft,
    required this.accentInk,
  });

  final bool dark;
  final Color desk;
  final Color deskTop;
  final Color surface;
  final Color surfaceAlt;
  final Color page;
  final Color ink;
  final Color inkSoft;
  final Color line;
  final Color accent;
  final Color accentSoft;
  final Color accentInk;

  static const MidadPalette light = MidadPalette(
    dark: false,
    desk: Color(0xFFEDE6D9),
    deskTop: Color(0xFFF6F0E6),
    surface: Color(0xFFFFFCF7),
    surfaceAlt: Color(0xFFF4EDE1),
    page: Color(0xFFFFFDF8),
    ink: Color(0xFF1C1A16),
    inkSoft: Color(0xFF6C6457),
    line: Color(0xFFE3D9C7),
    accent: Color(0xFFB8452A),
    accentSoft: Color(0xFFF3DCD3),
    accentInk: Color(0xFF8A2F1B),
  );

  static const MidadPalette darkPalette = MidadPalette(
    dark: true,
    desk: Color(0xFF121110),
    deskTop: Color(0xFF191714),
    surface: Color(0xFF1C1A17),
    surfaceAlt: Color(0xFF24211D),
    page: Color(0xFF201E1A),
    ink: Color(0xFFF3EDE2),
    inkSoft: Color(0xFFA29A8C),
    line: Color(0xFF322E28),
    accent: Color(0xFFE4765A),
    accentSoft: Color(0xFF3A251F),
    accentInk: Color(0xFFFFB9A4),
  );

  /// Editorial cover tones, tuned to sit next to warm paper.
  static const List<Color> covers = <Color>[
    Color(0xFF2E3D5C),
    Color(0xFF7B4630),
    Color(0xFF3D5A46),
    Color(0xFF5F4560),
    Color(0xFF9A7328),
    Color(0xFF2F4749),
    Color(0xFF8C3B3B),
    Color(0xFF4A4A6A),
  ];

  /// Ink colours offered in the pen shelf.
  static const List<Color> inks = <Color>[
    Color(0xFF1B1A17),
    Color(0xFF4A5568),
    Color(0xFFB8452A),
    Color(0xFFC2762A),
    Color(0xFF3D5A46),
    Color(0xFF2E5A88),
    Color(0xFF2E3D5C),
    Color(0xFF5F4560),
    Color(0xFF8C3B3B),
    Color(0xFF9A7328),
    Color(0xFF2F4749),
    Color(0xFFEFE6D4),
  ];

  static MidadPalette of(BuildContext context) {
    final ext = Theme.of(context).extension<MidadPalette>();
    return ext ?? light;
  }

  @override
  MidadPalette copyWith({
    bool? dark,
    Color? desk,
    Color? deskTop,
    Color? surface,
    Color? surfaceAlt,
    Color? page,
    Color? ink,
    Color? inkSoft,
    Color? line,
    Color? accent,
    Color? accentSoft,
    Color? accentInk,
  }) {
    return MidadPalette(
      dark: dark ?? this.dark,
      desk: desk ?? this.desk,
      deskTop: deskTop ?? this.deskTop,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      page: page ?? this.page,
      ink: ink ?? this.ink,
      inkSoft: inkSoft ?? this.inkSoft,
      line: line ?? this.line,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      accentInk: accentInk ?? this.accentInk,
    );
  }

  @override
  MidadPalette lerp(ThemeExtension<MidadPalette>? other, double t) {
    if (other is! MidadPalette) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return MidadPalette(
      dark: t < 0.5 ? dark : other.dark,
      desk: mix(desk, other.desk),
      deskTop: mix(deskTop, other.deskTop),
      surface: mix(surface, other.surface),
      surfaceAlt: mix(surfaceAlt, other.surfaceAlt),
      page: mix(page, other.page),
      ink: mix(ink, other.ink),
      inkSoft: mix(inkSoft, other.inkSoft),
      line: mix(line, other.line),
      accent: mix(accent, other.accent),
      accentSoft: mix(accentSoft, other.accentSoft),
      accentInk: mix(accentInk, other.accentInk),
    );
  }
}

class MidadRadius {
  static const double card = 22;
  static const double sheet = 26;
  static const double chip = 999;
  static const double cover = 16;
}

class MidadTheme {
  static const String arabicFont = 'ElMessiri';
  static const String latinFont = 'Inter';

  static ThemeData build(Brightness brightness) {
    final p = brightness == Brightness.dark
        ? MidadPalette.darkPalette
        : MidadPalette.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: p.accent,
      brightness: brightness,
    ).copyWith(
      primary: p.accent,
      onPrimary:
          brightness == Brightness.dark ? const Color(0xFF2A1109) : Colors.white,
      secondary: p.accent,
      surface: p.surface,
      onSurface: p.ink,
      outline: p.line,
    );

    final text = TextTheme(
      displayLarge: TextStyle(
        fontFamily: arabicFont,
        fontSize: 34,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: p.ink,
      ),
      displayMedium: TextStyle(
        fontFamily: arabicFont,
        fontSize: 28,
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: p.ink,
      ),
      titleLarge: TextStyle(
        fontFamily: arabicFont,
        fontSize: 21,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: p.ink,
      ),
      titleMedium: TextStyle(
        fontFamily: arabicFont,
        fontSize: 17,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: p.ink,
      ),
      bodyLarge: TextStyle(
        fontFamily: arabicFont,
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: p.ink,
      ),
      bodyMedium: TextStyle(
        fontFamily: arabicFont,
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: p.ink,
      ),
      bodySmall: TextStyle(
        fontFamily: arabicFont,
        fontSize: 12.5,
        height: 1.4,
        fontWeight: FontWeight.w400,
        color: p.inkSoft,
      ),
      labelLarge: TextStyle(
        fontFamily: arabicFont,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: p.ink,
      ),
      labelMedium: TextStyle(
        fontFamily: arabicFont,
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        color: p.inkSoft,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.desk,
      canvasColor: p.desk,
      fontFamily: arabicFont,
      textTheme: text,
      extensions: <ThemeExtension<dynamic>>[p],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: p.ink,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: p.ink, size: 22),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.ink,
        contentTextStyle:
            TextStyle(fontFamily: arabicFont, color: p.desk, fontSize: 14),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: p.surface,
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(MidadRadius.sheet)),
        ),
        showDragHandle: false,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: p.accent,
        inactiveTrackColor: p.line,
        thumbColor: p.accent,
        overlayColor: p.accent.withValues(alpha: 0.12),
        trackHeight: 4,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.accent,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.accent,
        selectionColor: p.accentSoft,
        selectionHandleColor: p.accent,
      ),
    );
  }
}

/// Small caps label used for section overlines.
class OverlineText extends StatelessWidget {
  const OverlineText(this.text, {super.key, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    final isArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
    return Text(
      text,
      style: TextStyle(
        fontFamily: isArabic ? MidadTheme.arabicFont : MidadTheme.latinFont,
        fontSize: 10.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.4,
        color: color ?? p.inkSoft,
      ),
    );
  }
}

/// Tabular figures for page counts and dates.
class NumText extends StatelessWidget {
  const NumText(
    this.text, {
    super.key,
    this.size = 12.5,
    this.color,
    this.weight = FontWeight.w500,
  });
  final String text;
  final double size;
  final Color? color;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    final isArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
    return Text(
      text,
      style: TextStyle(
        fontFamily: isArabic ? MidadTheme.arabicFont : MidadTheme.latinFont,
        fontSize: size,
        fontWeight: weight,
        color: color ?? p.inkSoft,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
