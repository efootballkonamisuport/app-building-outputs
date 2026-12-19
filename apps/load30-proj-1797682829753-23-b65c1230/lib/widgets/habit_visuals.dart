import 'package:flutter/material.dart';

Color habitForeground(BuildContext context, Color color) {
  final bool dark = Theme.of(context).brightness == Brightness.dark;
  return dark ? Color.lerp(color, Colors.white, 0.55)! : color;
}

Color habitContainer(BuildContext context, Color color) {
  final bool dark = Theme.of(context).brightness == Brightness.dark;
  return color.withValues(alpha: dark ? 0.30 : 0.14);
}
