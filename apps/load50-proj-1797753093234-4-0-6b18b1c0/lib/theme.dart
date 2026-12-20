import 'package:flutter/material.dart';

const Color kSeedColor = Color(0xFF3F5BD9);

const List<Color> habitAccents = [
  Color(0xFF3F5BD9),
  Color(0xFF0E8A6E),
  Color(0xFFC25E00),
  Color(0xFF7B4FC9),
  Color(0xFFC2366B),
  Color(0xFF0E7C93),
  Color(0xFF9A6B00),
  Color(0xFF5C6B2F),
];

Color habitAccentColor(int index, Brightness brightness) {
  final base = habitAccents[index % habitAccents.length];
  if (brightness == Brightness.dark) {
    return Color.lerp(base, Colors.white, 0.45)!;
  }
  return base;
}

Color habitAccentSurface(int index, ColorScheme scheme) {
  final accent = habitAccentColor(index, scheme.brightness);
  final alpha = scheme.brightness == Brightness.dark ? 0.24 : 0.13;
  return Color.alphaBlend(
    accent.withValues(alpha: alpha),
    scheme.surfaceContainerHighest,
  );
}

Color successColor(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF8BD99B)
      : const Color(0xFF2E7D32);
}

ThemeData buildAppTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: kSeedColor,
    brightness: brightness,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      scrolledUnderElevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainer,
      indicatorColor: scheme.secondaryContainer,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      elevation: 0,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant),
  );
}
