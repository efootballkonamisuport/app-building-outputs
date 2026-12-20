import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final style = args.length > 1 ? args[1] : 'Modern (Material 3)';
  final seed = _seedFor('$name|$style');

  const int size = 1024;
  const int supersample = 2;
  const int canvas = size * supersample;

  final full = img.Image(width: canvas, height: canvas, numChannels: 4);
  _paintBackdrop(full, seed);
  _paintSymbol(full);

  final foreground = img.Image(width: canvas, height: canvas, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _paintSymbol(foreground);

  final fullOut = img.copyResize(
    full,
    width: size,
    height: size,
    interpolation: img.Interpolation.average,
  );
  final foregroundOut = img.copyResize(
    foreground,
    width: size,
    height: size,
    interpolation: img.Interpolation.average,
  );

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(fullOut));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foregroundOut));

  stdout.writeln('Generated launcher icons for $name ($style).');
}

int _seedFor(String value) {
  var hash = 0x811c9dc5;
  for (final code in value.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

void _paintBackdrop(img.Image image, int seed) {
  final width = image.width;
  final height = image.height;
  const startR = 0;
  const startG = 70;
  const startB = 58;
  const endR = 0;
  const endG = 158;
  const endB = 124;

  for (var y = 0; y < height; y++) {
    final fy = y / (height - 1);
    for (var x = 0; x < width; x++) {
      final fx = x / (width - 1);
      final t = (fx * 0.42 + fy * 0.58).clamp(0.0, 1.0);
      final r = (startR + (endR - startR) * t).round();
      final g = (startG + (endG - startG) * t).round();
      final b = (startB + (endB - startB) * t).round();
      image.setPixelRgba(x, y, r, g, b, 255);
    }
  }

  final random = math.Random(seed);
  final jitter = random.nextDouble();

  img.fillCircle(
    image,
    x: (width * (0.82 + jitter * 0.04)).round(),
    y: (height * (0.14 + jitter * 0.03)).round(),
    radius: (width * 0.34).round(),
    color: img.ColorRgba8(120, 240, 200, 24),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: (width * 0.06).round(),
    y: (height * (0.94 - jitter * 0.04)).round(),
    radius: (width * 0.36).round(),
    color: img.ColorRgba8(0, 38, 32, 56),
    antialias: true,
  );

  for (var i = 0; i < 7; i++) {
    final x = (width * (0.08 + random.nextDouble() * 0.84)).round();
    final y = (height * (0.08 + random.nextDouble() * 0.84)).round();
    final radius = (width * (0.005 + random.nextDouble() * 0.008)).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: radius,
      color: img.ColorRgba8(255, 255, 255, 44),
      antialias: true,
    );
  }
}

void _paintSymbol(img.Image image) {
  final unit = image.width / 1024.0;
  int p(num value) => (value * unit).round();

  final card = img.ColorRgba8(255, 252, 244, 255);
  final cardShadow = img.ColorRgba8(0, 36, 29, 70);
  final line = img.ColorRgba8(168, 206, 194, 255);
  final done = img.ColorRgba8(0, 133, 111, 255);
  final pending = img.ColorRgba8(111, 158, 145, 255);
  final white = img.ColorRgba8(255, 255, 255, 255);
  final amber = img.ColorRgba8(255, 196, 77, 255);
  final deep = img.ColorRgba8(11, 74, 61, 255);
  final badgeShadow = img.ColorRgba8(0, 36, 29, 55);

  img.fillRect(
    image,
    x1: p(236),
    y1: p(242),
    x2: p(744),
    y2: p(804),
    radius: p(100),
    color: cardShadow,
  );
  img.fillRect(
    image,
    x1: p(236),
    y1: p(218),
    x2: p(744),
    y2: p(782),
    radius: p(100),
    color: card,
  );

  const rowCenters = <int>[346, 492, 638];
  const rowEnds = <int>[664, 664, 580];

  for (var i = 0; i < rowCenters.length; i++) {
    final cy = rowCenters[i];
    final completed = i < 2;
    if (completed) {
      img.fillCircle(
        image,
        x: p(328),
        y: p(cy),
        radius: p(36),
        color: done,
        antialias: true,
      );
      _drawCheck(image, p(328), p(cy), 36 * unit, 12 * unit, white);
    } else {
      img.fillCircle(
        image,
        x: p(328),
        y: p(cy),
        radius: p(36),
        color: pending,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: p(328),
        y: p(cy),
        radius: p(24),
        color: card,
        antialias: true,
      );
    }
    img.fillRect(
      image,
      x1: p(394),
      y1: p(cy - 14),
      x2: p(rowEnds[i]),
      y2: p(cy + 14),
      radius: p(14),
      color: line,
    );
  }

  img.fillCircle(
    image,
    x: p(728),
    y: p(726),
    radius: p(120),
    color: badgeShadow,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: p(728),
    y: p(716),
    radius: p(120),
    color: white,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: p(728),
    y: p(716),
    radius: p(104),
    color: amber,
    antialias: true,
  );
  _drawCheck(image, p(728), p(716), 48 * unit, 21 * unit, deep);
}

void _drawCheck(
  img.Image image,
  int cx,
  int cy,
  double radius,
  double thickness,
  img.Color color,
) {
  int x(double factor) => (cx + radius * factor).round();
  int y(double factor) => (cy + radius * factor).round();

  _drawRoundSegment(
    image,
    x(-0.62),
    y(0.04),
    x(-0.16),
    y(0.50),
    thickness,
    color,
  );
  _drawRoundSegment(
    image,
    x(-0.16),
    y(0.50),
    x(0.66),
    y(-0.46),
    thickness,
    color,
  );
}

void _drawRoundSegment(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  double thickness,
  img.Color color,
) {
  img.drawLine(
    image,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
  );
  final cap = (thickness / 2).round();
  img.fillCircle(image, x: x1, y: y1, radius: cap, color: color);
  img.fillCircle(image, x: x2, y: y2, radius: cap, color: color);
}
