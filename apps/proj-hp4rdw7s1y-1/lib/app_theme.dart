import 'package:flutter/material.dart';

const Color _seedColor = Color(0xFF6C4BE0);

ThemeData buildAppTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: _seedColor,
    brightness: brightness,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);

  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: scheme.onSurface,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        foregroundColor: scheme.onSurface,
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    ),
  );
}

class SkyPalette {
  const SkyPalette({
    required this.gradient,
    required this.starColor,
    required this.starOpacity,
    required this.fireworkColors,
    required this.horizonGlow,
    required this.hintSurface,
    required this.hintForeground,
    required this.hintIcon,
  });

  final List<Color> gradient;
  final Color starColor;
  final double starOpacity;
  final List<Color> fireworkColors;
  final Color horizonGlow;
  final Color hintSurface;
  final Color hintForeground;
  final Color hintIcon;
}

const SkyPalette darkSky = SkyPalette(
  gradient: [Color(0xFF050716), Color(0xFF0D1233), Color(0xFF1C1240)],
  starColor: Color(0xFFE9E6FF),
  starOpacity: 0.7,
  fireworkColors: [
    Color(0xFFB8A1FF),
    Color(0xFFFF8FC7),
    Color(0xFF6FE7F2),
    Color(0xFFFFD166),
    Color(0xFF8CF2B0),
    Color(0xFFFF9E80),
  ],
  horizonGlow: Color(0xFF6C4BE0),
  hintSurface: Color(0xFF231F42),
  hintForeground: Color(0xFFF3EEFF),
  hintIcon: Color(0xFFD9CCFF),
);

const SkyPalette lightSky = SkyPalette(
  gradient: [Color(0xFFE9E6FF), Color(0xFFDDE6FF), Color(0xFFFFE9F1)],
  starColor: Color(0xFFFFFFFF),
  starOpacity: 0.55,
  fireworkColors: [
    Color(0xFF5B3FBF),
    Color(0xFFD12E7D),
    Color(0xFF007C91),
    Color(0xFFB85C00),
    Color(0xFF1E8E4E),
    Color(0xFFD4432F),
  ],
  horizonGlow: Color(0xFFB7A5FF),
  hintSurface: Color(0xFFFFFFFF),
  hintForeground: Color(0xFF262040),
  hintIcon: Color(0xFF5B3FBF),
);

SkyPalette skyPaletteFor(Brightness brightness) =>
    brightness == Brightness.dark ? darkSky : lightSky;
