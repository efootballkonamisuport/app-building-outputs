import 'package:flutter/material.dart';

import '../models/note.dart';

class AppTheme {
  const AppTheme._();

  static const Color _lightBg = Color(0xFFF6F2EA);
  static const Color _lightSurface = Color(0xFFFFFDF8);
  static const Color _lightInk = Color(0xFF211D17);
  static const Color _lightPrimary = Color(0xFF2E6B5B);
  static const Color _lightAccent = Color(0xFF8A4F0E);

  static const Color _darkBg = Color(0xFF12100D);
  static const Color _darkSurface = Color(0xFF1C1915);
  static const Color _darkInk = Color(0xFFF1EADD);
  static const Color _darkPrimary = Color(0xFF8FD3BC);
  static const Color _darkAccent = Color(0xFFF0B96B);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final Color background = isDark ? _darkBg : _lightBg;
    final Color surface = isDark ? _darkSurface : _lightSurface;
    final Color ink = isDark ? _darkInk : _lightInk;
    final Color primary = isDark ? _darkPrimary : _lightPrimary;
    final Color accent = isDark ? _darkAccent : _lightAccent;

    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
    ).copyWith(
      primary: primary,
      onPrimary: isDark ? const Color(0xFF07332A) : Colors.white,
      secondary: accent,
      onSecondary: isDark ? const Color(0xFF3A2400) : Colors.white,
      surface: surface,
      onSurface: ink,
      onSurfaceVariant:
          isDark ? const Color(0xFFCBC1B2) : const Color(0xFF5C5346),
      outline: isDark ? const Color(0xFF3B342B) : const Color(0xFFD8CFBF),
      outlineVariant:
          isDark ? const Color(0xFF2A251F) : const Color(0xFFEAE1D3),
      surfaceContainerHighest:
          isDark ? const Color(0xFF2A251F) : const Color(0xFFEFE8DC),
      error: isDark ? const Color(0xFFF09A86) : const Color(0xFFB23A2E),
      onError: isDark ? const Color(0xFF3B0A02) : Colors.white,
    );

    final TextTheme base = ThemeData(brightness: brightness).textTheme;
    final TextTheme text = base.copyWith(
      displaySmall: base.displaySmall?.copyWith(
        fontSize: 34,
        height: 1.12,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: ink,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontSize: 24,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: ink,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 20,
        height: 1.25,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 16,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontSize: 16,
        height: 1.4,
        color: ink,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 14.5,
        height: 1.4,
        color: ink,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 14,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: ink,
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontSize: 12,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        color: ink,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontSize: 11.5,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.7,
        color: scheme.onSurfaceVariant,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      textTheme: text,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      iconTheme: IconThemeData(color: ink, size: 22),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF211D18) : const Color(0xFFF0EADE),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        hintStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: primary, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          side: BorderSide(color: scheme.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          iconSize: 22,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            isDark ? const Color(0xFF2E2922) : const Color(0xFF241F18),
        contentTextStyle:
            const TextStyle(color: Color(0xFFF6F1E8), fontSize: 14.5),
        actionTextColor:
            isDark ? const Color(0xFF8FD3BC) : const Color(0xFFF0C98C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: surface,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
    );
  }
}

class NoteTintColors {
  const NoteTintColors({required this.rule, required this.wash});

  final Color rule;
  final Color wash;

  static NoteTintColors of(BuildContext context, NoteTint tint) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      switch (tint) {
        case NoteTint.paper:
          return const NoteTintColors(
            rule: Color(0xFFD8B67E),
            wash: Color(0xFF2C2619),
          );
        case NoteTint.sage:
          return const NoteTintColors(
            rule: Color(0xFF8FD3BC),
            wash: Color(0xFF1B2E26),
          );
        case NoteTint.amber:
          return const NoteTintColors(
            rule: Color(0xFFF0B96B),
            wash: Color(0xFF332714),
          );
        case NoteTint.rose:
          return const NoteTintColors(
            rule: Color(0xFFE79A93),
            wash: Color(0xFF331F1D),
          );
      }
    }
    switch (tint) {
      case NoteTint.paper:
        return const NoteTintColors(
          rule: Color(0xFFB48A52),
          wash: Color(0xFFF3EAD8),
        );
      case NoteTint.sage:
        return const NoteTintColors(
          rule: Color(0xFF4E8A6E),
          wash: Color(0xFFDDEBE2),
        );
      case NoteTint.amber:
        return const NoteTintColors(
          rule: Color(0xFFC77E2E),
          wash: Color(0xFFF6E3C6),
        );
      case NoteTint.rose:
        return const NoteTintColors(
          rule: Color(0xFFB5605A),
          wash: Color(0xFFF3DFDD),
        );
    }
  }

  static String label(NoteTint tint) {
    switch (tint) {
      case NoteTint.paper:
        return 'Paper';
      case NoteTint.sage:
        return 'Sage';
      case NoteTint.amber:
        return 'Amber';
      case NoteTint.rose:
        return 'Rose';
    }
  }
}
