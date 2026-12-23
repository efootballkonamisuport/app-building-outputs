import 'dart:math' as math;

import 'package:flutter/material.dart';

class HabitIconOption {
  const HabitIconOption(this.icon, this.label);

  final IconData icon;
  final String label;
}

const List<HabitIconOption> habitIconOptions = <HabitIconOption>[
  HabitIconOption(Icons.water_drop_rounded, 'ماء'),
  HabitIconOption(Icons.menu_book_rounded, 'قراءة'),
  HabitIconOption(Icons.directions_walk_rounded, 'مشي'),
  HabitIconOption(Icons.self_improvement_rounded, 'تأمل'),
  HabitIconOption(Icons.bedtime_rounded, 'نوم'),
  HabitIconOption(Icons.fitness_center_rounded, 'رياضة'),
  HabitIconOption(Icons.favorite_rounded, 'صحة'),
  HabitIconOption(Icons.spa_rounded, 'عناية'),
  HabitIconOption(Icons.edit_note_rounded, 'كتابة'),
  HabitIconOption(Icons.savings_rounded, 'ادخار'),
  HabitIconOption(Icons.language_rounded, 'لغة'),
  HabitIconOption(Icons.palette_rounded, 'فن'),
  HabitIconOption(Icons.music_note_rounded, 'موسيقى'),
  HabitIconOption(Icons.restaurant_rounded, 'طعام'),
  HabitIconOption(Icons.clean_hands_rounded, 'نظافة'),
  HabitIconOption(Icons.local_florist_rounded, 'طبيعة'),
];

class HabitPalette {
  static const List<Color> _colors = <Color>[
    Color(0xFF1E7A5C),
    Color(0xFF2F62D8),
    Color(0xFFB0620A),
    Color(0xFF7A48C2),
    Color(0xFFC13C68),
    Color(0xFF007C83),
    Color(0xFFB84A24),
  ];

  static const List<String> _labels = <String>[
    'أخضر',
    'أزرق',
    'عنبري',
    'بنفسجي',
    'وردي',
    'فيروزي',
    'برتقالي',
  ];

  static int get length => _colors.length;

  static String label(int index) => _labels[index.clamp(0, _labels.length - 1)];

  static Color base(int index) => _colors[index.clamp(0, _colors.length - 1)];

  static Color foreground(int index, Brightness brightness) {
    final hsl = HSLColor.fromColor(base(index));
    if (brightness == Brightness.dark) {
      return hsl.withLightness(0.76).toColor();
    }
    return hsl
        .withLightness(0.31)
        .withSaturation(math.min(1, hsl.saturation * 1.05))
        .toColor();
  }

  static Color softBackground(int index, Brightness brightness) {
    return base(index).withValues(alpha: brightness == Brightness.dark ? 0.20 : 0.13);
  }

  static Color strong(int index, Brightness brightness) {
    final hsl = HSLColor.fromColor(base(index));
    if (brightness == Brightness.dark) {
      return hsl.withLightness(0.68).toColor();
    }
    return hsl.withLightness(math.min(hsl.lightness, 0.40)).toColor();
  }
}

class AppTheme {
  static const Color _lightPrimary = Color(0xFF176B52);
  static const Color _darkPrimary = Color(0xFF8AD8B7);
  static const Color heroText = Color(0xFFF7FFF9);
  static const Color heroAccent = Color(0xFFFFE09A);

  static ColorScheme _lightScheme() {
    final base = ColorScheme.fromSeed(
      seedColor: _lightPrimary,
      brightness: Brightness.light,
    );
    return base.copyWith(
      primary: _lightPrimary,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFB4F1D6),
      onPrimaryContainer: const Color(0xFF002117),
      tertiary: const Color(0xFF925B00),
      onTertiary: Colors.white,
      tertiaryContainer: const Color(0xFFFFDDB3),
      onTertiaryContainer: const Color(0xFF2E1700),
      surface: const Color(0xFFF6FAF5),
      onSurface: const Color(0xFF171D1A),
      onSurfaceVariant: const Color(0xFF3F4944),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFF0F5F0),
      surfaceContainer: const Color(0xFFEAEFEA),
      surfaceContainerHigh: const Color(0xFFE4EAE5),
      surfaceContainerHighest: const Color(0xFFDEE4DF),
      outline: const Color(0xFF6F7973),
      outlineVariant: const Color(0xFFBEC9C2),
      inverseSurface: const Color(0xFF2C322F),
      onInverseSurface: const Color(0xFFEDF2ED),
    );
  }

  static ColorScheme _darkScheme() {
    final base = ColorScheme.fromSeed(
      seedColor: _lightPrimary,
      brightness: Brightness.dark,
    );
    return base.copyWith(
      primary: _darkPrimary,
      onPrimary: const Color(0xFF003826),
      primaryContainer: const Color(0xFF00513C),
      onPrimaryContainer: const Color(0xFFB1F1D5),
      tertiary: const Color(0xFFFFB95F),
      onTertiary: const Color(0xFF4A2800),
      tertiaryContainer: const Color(0xFF6A3C00),
      onTertiaryContainer: const Color(0xFFFFDCB7),
      surface: const Color(0xFF0E1512),
      onSurface: const Color(0xFFDEE4DF),
      onSurfaceVariant: const Color(0xFFBEC9C2),
      surfaceContainerLowest: const Color(0xFF090F0C),
      surfaceContainerLow: const Color(0xFF161D1A),
      surfaceContainer: const Color(0xFF1A211E),
      surfaceContainerHigh: const Color(0xFF242C28),
      surfaceContainerHighest: const Color(0xFF2F3733),
      outline: const Color(0xFF88938C),
      outlineVariant: const Color(0xFF3F4943),
      inverseSurface: const Color(0xFFDEE4DF),
      onInverseSurface: const Color(0xFF2B322E),
    );
  }

  static TextTheme _textTheme(TextTheme base) {
    TextStyle? style(
      TextStyle? source, {
      double? fontSize,
      FontWeight? fontWeight,
      double? height,
      double? letterSpacing,
    }) {
      return source?.copyWith(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height,
        letterSpacing: letterSpacing ?? 0,
      );
    }

    return base.copyWith(
      headlineLarge: style(base.headlineLarge, fontWeight: FontWeight.w800, height: 1.25),
      headlineMedium: style(base.headlineMedium, fontWeight: FontWeight.w800, height: 1.25),
      headlineSmall: style(base.headlineSmall, fontWeight: FontWeight.w800, height: 1.3),
      titleLarge: style(base.titleLarge, fontSize: 20, fontWeight: FontWeight.w800, height: 1.35),
      titleMedium: style(base.titleMedium, fontSize: 16, fontWeight: FontWeight.w700, height: 1.4),
      titleSmall: style(base.titleSmall, fontSize: 14, fontWeight: FontWeight.w700, height: 1.4),
      bodyLarge: style(base.bodyLarge, fontSize: 16, height: 1.55),
      bodyMedium: style(base.bodyMedium, fontSize: 14, height: 1.55),
      bodySmall: style(base.bodySmall, fontSize: 12.5, height: 1.45),
      labelLarge: style(base.labelLarge, fontSize: 14.5, fontWeight: FontWeight.w700, height: 1.3),
      labelMedium: style(base.labelMedium, fontSize: 12.5, fontWeight: FontWeight.w600, height: 1.35),
      labelSmall: style(base.labelSmall, fontSize: 11.5, fontWeight: FontWeight.w600, height: 1.3),
    );
  }

  static ThemeData _build(ColorScheme scheme, Brightness brightness) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
    );
    final textTheme = _textTheme(base.textTheme);

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 76,
        elevation: 0,
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          side: BorderSide(color: scheme.outlineVariant),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        hintStyle: textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant.withValues(alpha: 0.75)),
        errorStyle: textTheme.bodySmall?.copyWith(color: scheme.error),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.8),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        modalBackgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: scheme.outlineVariant,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        elevation: 2,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.6),
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
      ),
    );
  }

  static ThemeData light() => _build(_lightScheme(), Brightness.light);

  static ThemeData dark() => _build(_darkScheme(), Brightness.dark);
}
