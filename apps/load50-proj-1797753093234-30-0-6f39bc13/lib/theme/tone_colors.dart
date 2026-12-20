import 'package:flutter/material.dart';

/// Three tonal roles used to give each habit a friendly identity without
/// leaving the app's seeded color scheme.
class ToneColors {
  const ToneColors._();

  static const int count = 3;

  static Color container(ColorScheme scheme, int tone) {
    return switch (tone) {
      0 => scheme.primaryContainer,
      1 => scheme.secondaryContainer,
      _ => scheme.tertiaryContainer,
    };
  }

  static Color onContainer(ColorScheme scheme, int tone) {
    return switch (tone) {
      0 => scheme.onPrimaryContainer,
      1 => scheme.onSecondaryContainer,
      _ => scheme.onTertiaryContainer,
    };
  }

  static String label(int tone) {
    return switch (tone) {
      0 => 'Fresh green',
      1 => 'Soft sage',
      _ => 'Calm sky',
    };
  }
}
