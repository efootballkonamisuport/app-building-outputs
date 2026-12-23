import 'package:flutter/material.dart';

@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  static const light = StatusColors(
    success: Color(0xFF176B4A),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFDDF3E7),
    onSuccessContainer: Color(0xFF083522),
    warning: Color(0xFF8A5200),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFBE8CC),
    onWarningContainer: Color(0xFF422700),
  );

  static const dark = StatusColors(
    success: Color(0xFF7AD9AE),
    onSuccess: Color(0xFF062E1E),
    successContainer: Color(0xFF143D2C),
    onSuccessContainer: Color(0xFFC9F5E0),
    warning: Color(0xFFF2BE6E),
    onWarning: Color(0xFF452A00),
    warningContainer: Color(0xFF3C2B12),
    onWarningContainer: Color(0xFFFFE1B0),
  );

  @override
  StatusColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
  }) {
    return StatusColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    );
  }

  @override
  StatusColors lerp(ThemeExtension<StatusColors>? other, double t) {
    if (other is! StatusColors) return this;
    return StatusColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
    );
  }
}

class AppTheme {
  AppTheme._();

  static const _light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF0E5A46),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD5EFE5),
    onPrimaryContainer: Color(0xFF062E23),
    secondary: Color(0xFFA33F1A),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFBE4D9),
    onSecondaryContainer: Color(0xFF4A1C0C),
    tertiary: Color(0xFF315B8A),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFD9E6F7),
    onTertiaryContainer: Color(0xFF102B45),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFCE1DE),
    onErrorContainer: Color(0xFF4D0A06),
    surface: Color(0xFFFFFEFA),
    onSurface: Color(0xFF17201C),
    surfaceContainerLowest: Color(0xFFF4F2EC),
    surfaceContainerLow: Color(0xFFFAF8F2),
    surfaceContainer: Color(0xFFF0EDE5),
    surfaceContainerHigh: Color(0xFFE9E5DC),
    surfaceContainerHighest: Color(0xFFE1DDD3),
    onSurfaceVariant: Color(0xFF56635D),
    outline: Color(0xFF8A918B),
    outlineVariant: Color(0xFFD8D4C9),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF2B3530),
    onInverseSurface: Color(0xFFF3F1EA),
    inversePrimary: Color(0xFF8CD6BB),
    surfaceTint: Color(0xFF0E5A46),
  );

  static const _dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF7ADBB8),
    onPrimary: Color(0xFF062E23),
    primaryContainer: Color(0xFF16473A),
    onPrimaryContainer: Color(0xFFC9F5E0),
    secondary: Color(0xFFFFA985),
    onSecondary: Color(0xFF4A1C0C),
    secondaryContainer: Color(0xFF48251A),
    onSecondaryContainer: Color(0xFFFFDBCC),
    tertiary: Color(0xFFA8C7EE),
    onTertiary: Color(0xFF0F2B45),
    tertiaryContainer: Color(0xFF203C5A),
    onTertiaryContainer: Color(0xFFD5E5FA),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF5B1510),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF16201C),
    onSurface: Color(0xFFF2F0E8),
    surfaceContainerLowest: Color(0xFF0D1512),
    surfaceContainerLow: Color(0xFF131D19),
    surfaceContainer: Color(0xFF1B2722),
    surfaceContainerHigh: Color(0xFF25332D),
    surfaceContainerHighest: Color(0xFF303E38),
    onSurfaceVariant: Color(0xFFA9B6AF),
    outline: Color(0xFF7B8881),
    outlineVariant: Color(0xFF303D37),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE8E6DF),
    onInverseSurface: Color(0xFF1B2521),
    inversePrimary: Color(0xFF0E5A46),
    surfaceTint: Color(0xFF7ADBB8),
  );

  static ThemeData get light => _build(_light, StatusColors.light);

  static ThemeData get dark => _build(_dark, StatusColors.dark);

  static ThemeData _build(ColorScheme scheme, StatusColors status) {
    final isDark = scheme.brightness == Brightness.dark;
    final textTheme = TextTheme(
      displayLarge: TextStyle(
        fontSize: 38,
        height: 1.2,
        fontWeight: FontWeight.w800,
        color: scheme.onSurface,
      ),
      displayMedium: TextStyle(
        fontSize: 32,
        height: 1.2,
        fontWeight: FontWeight.w800,
        color: scheme.onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: 26,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        height: 1.35,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        height: 1.4,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        height: 1.4,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: scheme.onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: scheme.onSurface,
      ),
      bodySmall: TextStyle(
        fontSize: 12.5,
        height: 1.4,
        fontWeight: FontWeight.w400,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 12.5,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: scheme.onSurfaceVariant,
      ),
      labelSmall: TextStyle(
        fontSize: 11.5,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: scheme.onSurfaceVariant,
      ),
    );

    final rounded16 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surfaceContainerLowest,
      textTheme: textTheme,
      extensions: [status],
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: scheme.onSurface,
        titleTextStyle: textTheme.titleLarge,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 52)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
          shape: WidgetStatePropertyAll(rounded16),
          elevation: const WidgetStatePropertyAll(0),
          textStyle: WidgetStatePropertyAll(
            TextStyle(fontSize: 15, height: 1.25, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 52)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
          shape: WidgetStatePropertyAll(rounded16),
          side: WidgetStatePropertyAll(BorderSide(color: scheme.outlineVariant)),
          foregroundColor: WidgetStatePropertyAll(scheme.onSurface),
          textStyle: WidgetStatePropertyAll(
            TextStyle(fontSize: 15, height: 1.25, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          textStyle: WidgetStatePropertyAll(
            TextStyle(fontSize: 14, height: 1.25, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
          shape: const WidgetStatePropertyAll(CircleBorder()),
          foregroundColor: WidgetStatePropertyAll(scheme.onSurface),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: scheme.surface,
        showDragHandle: true,
        dragHandleColor: scheme.outlineVariant,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 2,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.onPrimary;
          return scheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return scheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return scheme.outlineVariant;
        }),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: scheme.onInverseSurface),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      shadowColor: isDark ? Colors.black.withValues(alpha: 0.5) : const Color(0xFF17201C).withValues(alpha: 0.12),
    );
  }
}

extension AppContextX on BuildContext {
  ColorScheme get scheme => Theme.of(this).colorScheme;

  TextTheme get texts => Theme.of(this).textTheme;

  StatusColors get status =>
      Theme.of(this).extension<StatusColors>() ?? StatusColors.light;

  bool get reduceMotion => MediaQuery.of(this).disableAnimations;

  Duration get motionFast =>
      reduceMotion ? Duration.zero : const Duration(milliseconds: 180);

  Duration get motionMedium =>
      reduceMotion ? Duration.zero : const Duration(milliseconds: 280);

  Duration get motionSlow =>
      reduceMotion ? Duration.zero : const Duration(milliseconds: 360);
}
