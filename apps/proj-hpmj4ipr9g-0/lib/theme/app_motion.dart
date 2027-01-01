import 'package:flutter/material.dart';

class AppMotion {
  const AppMotion._();

  static const Duration quick = Duration(milliseconds: 140);
  static const Duration standard = Duration(milliseconds: 240);
  static const Duration sheet = Duration(milliseconds: 320);

  static const Curve emphasized = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve exit = Cubic(0.4, 0.0, 1.0, 1.0);

  static const SpringDescription spring = SpringDescription(
    mass: 1,
    stiffness: 320,
    damping: 26,
  );

  static bool reduced(BuildContext context) {
    return MediaQuery.disableAnimationsOf(context);
  }

  static Duration adaptive(BuildContext context, Duration duration) {
    return reduced(context) ? Duration.zero : duration;
  }

  static Duration stagger(BuildContext context, int index) {
    if (reduced(context)) return Duration.zero;
    final clamped = index.clamp(0, 6);
    return Duration(milliseconds: 260 + clamped * 35);
  }
}
