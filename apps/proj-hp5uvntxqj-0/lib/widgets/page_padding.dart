import 'package:flutter/widgets.dart';

double horizontalPagePadding(
  BuildContext context, {
  double maxContentWidth = 720,
  double minPadding = 16,
}) {
  final double width = MediaQuery.sizeOf(context).width;
  if (width > maxContentWidth + minPadding * 2) {
    return (width - maxContentWidth) / 2;
  }
  return minPadding;
}
