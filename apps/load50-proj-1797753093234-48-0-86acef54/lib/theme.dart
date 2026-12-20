import 'package:flutter/material.dart';

const Color _seedColor = Color(0xFF4F46E5);

ThemeData buildAppTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: _seedColor,
    brightness: brightness,
    dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
  );
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
  );
  final textTheme = base.textTheme.apply(
    bodyColor: scheme.onSurface,
    displayColor: scheme.onSurface,
  );
  final buttonTextStyle = textTheme.labelLarge?.copyWith(
    fontWeight: FontWeight.w700,
  );

  return base.copyWith(
    textTheme: textTheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainer,
      indicatorColor: scheme.primaryContainer,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: buttonTextStyle,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: BorderSide(color: scheme.outline),
        textStyle: buttonTextStyle,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(64, 48),
        textStyle: buttonTextStyle,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.error, width: 2),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      side: BorderSide(color: scheme.outline, width: 2),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      modalBackgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      showDragHandle: false,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onInverseSurface,
      ),
      actionTextColor: scheme.inversePrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: scheme.surfaceContainerHighest,
      circularTrackColor: scheme.surfaceContainerHighest,
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: 0.6),
      thickness: 1,
      space: 1,
    ),
  );
}

class HabitAccent {
  const HabitAccent({
    required this.lightContainer,
    required this.lightOnContainer,
    required this.darkContainer,
    required this.darkOnContainer,
    required this.lightMarker,
    required this.darkMarker,
  });

  final Color lightContainer;
  final Color lightOnContainer;
  final Color darkContainer;
  final Color darkOnContainer;
  final Color lightMarker;
  final Color darkMarker;

  static const List<HabitAccent> values = [
    HabitAccent(
      lightContainer: Color(0xFFE2DFFF),
      lightOnContainer: Color(0xFF2D00E6),
      darkContainer: Color(0xFF34317A),
      darkOnContainer: Color(0xFFE2DFFF),
      lightMarker: Color(0xFF4836FF),
      darkMarker: Color(0xFFC3C0FF),
    ),
    HabitAccent(
      lightContainer: Color(0xFFC8F5E3),
      lightOnContainer: Color(0xFF00382A),
      darkContainer: Color(0xFF00513E),
      darkOnContainer: Color(0xFFA5F2D6),
      lightMarker: Color(0xFF006C51),
      darkMarker: Color(0xFF8AD6B7),
    ),
    HabitAccent(
      lightContainer: Color(0xFFFFE7B0),
      lightOnContainer: Color(0xFF3F2E00),
      darkContainer: Color(0xFF5D4500),
      darkOnContainer: Color(0xFFFFE08A),
      lightMarker: Color(0xFF8A5A00),
      darkMarker: Color(0xFFFFD166),
    ),
    HabitAccent(
      lightContainer: Color(0xFFFFD9E2),
      lightOnContainer: Color(0xFF65002F),
      darkContainer: Color(0xFF6B1F3F),
      darkOnContainer: Color(0xFFFFD9E2),
      lightMarker: Color(0xFFB4295B),
      darkMarker: Color(0xFFFFB1C8),
    ),
    HabitAccent(
      lightContainer: Color(0xFFCDE8FF),
      lightOnContainer: Color(0xFF003354),
      darkContainer: Color(0xFF004B76),
      darkOnContainer: Color(0xFFCDE8FF),
      lightMarker: Color(0xFF00658F),
      darkMarker: Color(0xFF93CDF6),
    ),
  ];

  static HabitAccent of(int index) => values[index % values.length];

  Color container(Brightness brightness) =>
      brightness == Brightness.dark ? darkContainer : lightContainer;

  Color onContainer(Brightness brightness) =>
      brightness == Brightness.dark ? darkOnContainer : lightOnContainer;

  Color marker(Brightness brightness) =>
      brightness == Brightness.dark ? darkMarker : lightMarker;
}
