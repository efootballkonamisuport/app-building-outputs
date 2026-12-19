import 'package:flutter/material.dart';

const Color seedColor = Color(0xFF2E7D5B);

const List<int> accentColorValues = <int>[
  0xFF2E7D5B,
  0xFF3A6EA5,
  0xFF8E5CC7,
  0xFFC25B3F,
  0xFFB07A1E,
  0xFF4C7A34,
];

Color successColorFor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF7ED9A0)
        : const Color(0xFF2E7D32);

ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: brightness,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainer,
      indicatorColor: scheme.secondaryContainer,
      height: 76,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
