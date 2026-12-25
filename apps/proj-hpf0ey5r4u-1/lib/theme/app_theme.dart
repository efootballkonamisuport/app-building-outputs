import 'package:flutter/material.dart';

/// Palette for the "Sunset Darkroom" direction: warm paper, ink, coral light
/// and a violet neon accent lifted from a photo lab at dusk.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.ink,
    required this.muted,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.amber,
    required this.onAmber,
    required this.success,
    required this.warning,
    required this.error,
    required this.onError,
    required this.outline,
    required this.shadow,
  });

  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color ink;
  final Color muted;
  final Color primary;
  final Color onPrimary;
  final Color primarySoft;
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color amber;
  final Color onAmber;
  final Color success;
  final Color warning;
  final Color error;
  final Color onError;
  final Color outline;
  final Color shadow;

  static const light = AppPalette(
    bg: Color(0xFFFBF5EC),
    surface: Color(0xFFFFFDF9),
    surfaceAlt: Color(0xFFF3E8D8),
    ink: Color(0xFF1B1520),
    muted: Color(0xFF6A5E6F),
    primary: Color(0xFFC93B20),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFFFE3DA),
    accent: Color(0xFF5B45E0),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFEAE5FF),
    amber: Color(0xFFFFB74A),
    onAmber: Color(0xFF2B1A00),
    success: Color(0xFF1B7A50),
    warning: Color(0xFF8A4B00),
    error: Color(0xFFC0392B),
    onError: Color(0xFFFFFFFF),
    outline: Color(0xFFE3D6C5),
    shadow: Color(0xFF2A1B10),
  );

  static const dark = AppPalette(
    bg: Color(0xFF100D14),
    surface: Color(0xFF1B1622),
    surfaceAlt: Color(0xFF282131),
    ink: Color(0xFFFBF3E9),
    muted: Color(0xFFB8ABBC),
    primary: Color(0xFFFF8266),
    onPrimary: Color(0xFF2B0B03),
    primarySoft: Color(0xFF44201B),
    accent: Color(0xFFC5B4FF),
    onAccent: Color(0xFF21124D),
    accentSoft: Color(0xFF2E2550),
    amber: Color(0xFFFFC46B),
    onAmber: Color(0xFF2B1A00),
    success: Color(0xFF6BD9A0),
    warning: Color(0xFFFFC46B),
    error: Color(0xFFFF8E86),
    onError: Color(0xFF3B0A07),
    outline: Color(0xFF342B3F),
    shadow: Color(0xFF000000),
  );

  @override
  AppPalette copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceAlt,
    Color? ink,
    Color? muted,
    Color? primary,
    Color? onPrimary,
    Color? primarySoft,
    Color? accent,
    Color? onAccent,
    Color? accentSoft,
    Color? amber,
    Color? onAmber,
    Color? success,
    Color? warning,
    Color? error,
    Color? onError,
    Color? outline,
    Color? shadow,
  }) {
    return AppPalette(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primarySoft: primarySoft ?? this.primarySoft,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentSoft: accentSoft ?? this.accentSoft,
      amber: amber ?? this.amber,
      onAmber: onAmber ?? this.onAmber,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      outline: outline ?? this.outline,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return AppPalette(
      bg: mix(bg, other.bg),
      surface: mix(surface, other.surface),
      surfaceAlt: mix(surfaceAlt, other.surfaceAlt),
      ink: mix(ink, other.ink),
      muted: mix(muted, other.muted),
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      primarySoft: mix(primarySoft, other.primarySoft),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      accentSoft: mix(accentSoft, other.accentSoft),
      amber: mix(amber, other.amber),
      onAmber: mix(onAmber, other.onAmber),
      success: mix(success, other.success),
      warning: mix(warning, other.warning),
      error: mix(error, other.error),
      onError: mix(onError, other.onError),
      outline: mix(outline, other.outline),
      shadow: mix(shadow, other.shadow),
    );
  }
}

/// Gradient moods used as in-app "photography" instead of binary assets.
const List<List<Color>> kScenePalettes = [
  [Color(0xFF3A1C71), Color(0xFFE9543F), Color(0xFFFFC371)],
  [Color(0xFF2B1B3D), Color(0xFFC65A22), Color(0xFFFFC857)],
  [Color(0xFF1B1440), Color(0xFF5669F2), Color(0xFF9A7BFF)],
  [Color(0xFF123B3B), Color(0xFF1E9E8F), Color(0xFFA8E6A1)],
  [Color(0xFF102A43), Color(0xFF3A86C8), Color(0xFF7B6CF6)],
  [Color(0xFF5B2A86), Color(0xFFFF6FA5), Color(0xFFFFC371)],
];

const List<String> kSceneMoodNames = [
  'غروب',
  'شارع',
  'حلم',
  'نعناع',
  'بحر',
  'ورد',
];

/// One spring catalogue for the whole app. Primary gestures use these values.
class AppMotion {
  static const SpringDescription spring = SpringDescription(
    mass: 1,
    stiffness: 360,
    damping: 19,
  );

  static const SpringDescription softSpring = SpringDescription(
    mass: 1,
    stiffness: 220,
    damping: 22,
  );

  static const Duration fast = Duration(milliseconds: 180);
  static const Duration base = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 380);
  static const Duration sheet = Duration(milliseconds: 320);
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
}

extension PaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;

  bool get reduceMotion => MediaQuery.maybeOf(this)?.disableAnimations ?? false;
}

class AppTheme {
  static ThemeData light() => _build(Brightness.light, AppPalette.light);
  static ThemeData dark() => _build(Brightness.dark, AppPalette.dark);

  static ThemeData _build(Brightness brightness, AppPalette p) {
    final seed = ColorScheme.fromSeed(
      seedColor: p.primary,
      brightness: brightness,
    );
    final scheme = seed.copyWith(
      primary: p.primary,
      onPrimary: p.onPrimary,
      secondary: p.accent,
      onSecondary: p.onAccent,
      tertiary: p.amber,
      onTertiary: p.onAmber,
      error: p.error,
      onError: p.onError,
      surface: p.surface,
      onSurface: p.ink,
      surfaceContainer: p.surface,
      surfaceContainerHigh: p.surfaceAlt,
      surfaceContainerHighest: p.surfaceAlt,
      surfaceContainerLow: p.bg,
      outline: p.outline,
      outlineVariant: p.outline,
      shadow: p.shadow,
      surfaceTint: Colors.transparent,
      inverseSurface: p.ink,
      onInverseSurface: p.bg,
    );

    final baseText = const TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        height: 1.22,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.25,
      ),
      headlineLarge: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        height: 1.25,
      ),
      headlineMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1.3,
      ),
      headlineSmall: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.35,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.35,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        height: 1.4,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      labelMedium: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        height: 1.25,
      ),
      labelSmall: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        height: 1.25,
      ),
    );
    final textTheme = baseText.apply(bodyColor: p.ink, displayColor: p.ink);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.bg,
      canvasColor: p.bg,
      extensions: [p],
      textTheme: textTheme,
      splashFactory: InkRipple.splashFactory,
      splashColor: p.primary.withValues(alpha: 0.10),
      highlightColor: Colors.transparent,
      hoverColor: p.primary.withValues(alpha: 0.05),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      dividerTheme: DividerThemeData(color: p.outline, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          disabledBackgroundColor: p.surfaceAlt,
          disabledForegroundColor: p.muted,
          minimumSize: const Size(48, 54),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: BorderSide(color: p.outline, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.accent,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: p.ink,
          minimumSize: const Size(48, 48),
          iconSize: 22,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surfaceAlt,
        hintStyle: TextStyle(color: p.muted, fontSize: 14, height: 1.4),
        labelStyle: TextStyle(color: p.muted, fontWeight: FontWeight.w600),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: p.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: p.error, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: p.error, width: 1.6),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.ink,
        contentTextStyle: TextStyle(
          color: p.bg,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
        actionTextColor: p.amber,
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? p.onPrimary : p.surface,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? p.primary : p.surfaceAlt,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? p.primary : p.outline,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.primary,
        selectionColor: p.primary.withValues(alpha: 0.25),
        selectionHandleColor: p.primary,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: p.ink,
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: TextStyle(
          color: p.bg,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.primary),
    );
  }
}
