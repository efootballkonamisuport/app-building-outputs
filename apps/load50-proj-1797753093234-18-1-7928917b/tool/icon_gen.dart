import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final String name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Habit Tracker';
  final String style =
      args.length > 1 && args[1].trim().isNotEmpty ? args[1].trim() : 'Modern';
  final _Palette palette = _paletteFor(style);

  final Directory output = Directory('assets/icon')
    ..createSync(recursive: true);

  final img.Image icon = _render(palette, transparent: false);
  final img.Image foreground = _render(palette, transparent: true);

  File('${output.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon, level: 6));
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout.writeln('Generated app icons for "$name" in "$style" style.');
}

img.Image _render(_Palette palette, {required bool transparent}) {
  final img.Image canvas = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(canvas, color: _color(0x000000, alpha: 0));

  if (!transparent) {
    _paintBackground(canvas, palette);
  }
  _paintChecklistSymbol(canvas, palette, withShadow: !transparent);
  return canvas;
}

void _paintBackground(img.Image canvas, _Palette palette) {
  for (var y = 0; y < _size; y++) {
    final img.Color color = _lerpColor(
      palette.backgroundTop,
      palette.backgroundBottom,
      y / (_size - 1),
    );
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: color,
      alphaBlend: false,
    );
  }

  img.fillCircle(
    canvas,
    x: 838,
    y: 146,
    radius: 392,
    color: _color(palette.glowTop),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 112,
    y: 936,
    radius: 360,
    color: _color(palette.glowBottom),
    antialias: true,
  );
}

void _paintChecklistSymbol(
  img.Image canvas,
  _Palette palette, {
  required bool withShadow,
}) {
  const int cardX = 246;
  const int cardY = 232;
  const int cardW = 500;
  const int cardH = 536;
  const int cardRadius = 72;

  final img.Color cardColor = _color(palette.card);
  final img.Color shadowColor = _color(palette.shadow);
  final img.Color primary = _color(palette.primary);
  final img.Color lineActive = _color(palette.lineActive);
  final img.Color lineMuted = _color(palette.lineMuted);
  final img.Color ring = _color(palette.ring);
  final img.Color accent = _color(palette.accent);
  final img.Color onAccent = _color(palette.onAccent);

  if (withShadow) {
    img.fillRect(
      canvas,
      x1: cardX + 14,
      y1: cardY + 18,
      x2: cardX + cardW + 13,
      y2: cardY + cardH + 17,
      radius: cardRadius,
      color: shadowColor,
    );
  }

  img.fillRect(
    canvas,
    x1: cardX,
    y1: cardY,
    x2: cardX + cardW - 1,
    y2: cardY + cardH - 1,
    radius: cardRadius,
    color: cardColor,
  );

  const int circleX = 338;
  const int circleRadius = 36;

  // First checked row.
  _paintCheckedRow(
    canvas,
    centerX: circleX,
    centerY: 354,
    radius: circleRadius,
    lineEndX: 648,
    circleColor: primary,
    checkColor: cardColor,
    lineColor: lineActive,
  );

  // Second checked row.
  _paintCheckedRow(
    canvas,
    centerX: circleX,
    centerY: 492,
    radius: circleRadius,
    lineEndX: 606,
    circleColor: primary,
    checkColor: cardColor,
    lineColor: lineActive,
  );

  // Third row, still open.
  img.fillCircle(
    canvas,
    x: circleX,
    y: 630,
    radius: circleRadius,
    color: ring,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: circleX,
    y: 630,
    radius: 24,
    color: cardColor,
    antialias: true,
  );
  _paintRoundedBar(
    canvas,
    x1: 404,
    x2: 560,
    y: 630,
    thickness: 32,
    color: lineMuted,
  );

  // Amber completion badge tucked into the lower right corner.
  const int badgeX = 752;
  const int badgeY = 744;
  const int badgeRadius = 92;
  img.fillCircle(
    canvas,
    x: badgeX,
    y: badgeY,
    radius: badgeRadius,
    color: accent,
    antialias: true,
  );
  _paintStroke(
    canvas,
    <List<int>>[
      <int>[badgeX - 34, badgeY + 2],
      <int>[badgeX - 10, badgeY + 26],
      <int>[badgeX + 38, badgeY - 26],
    ],
    color: onAccent,
    thickness: 24,
  );
}

void _paintCheckedRow(
  img.Image canvas, {
  required int centerX,
  required int centerY,
  required int radius,
  required int lineEndX,
  required img.Color circleColor,
  required img.Color checkColor,
  required img.Color lineColor,
}) {
  img.fillCircle(
    canvas,
    x: centerX,
    y: centerY,
    radius: radius,
    color: circleColor,
    antialias: true,
  );
  _paintStroke(
    canvas,
    <List<int>>[
      <int>[centerX - 16, centerY + 1],
      <int>[centerX - 4, centerY + 13],
      <int>[centerX + 18, centerY - 13],
    ],
    color: checkColor,
    thickness: 12,
  );
  _paintRoundedBar(
    canvas,
    x1: 404,
    x2: lineEndX,
    y: centerY,
    thickness: 32,
    color: lineColor,
  );
}

void _paintRoundedBar(
  img.Image canvas, {
  required int x1,
  required int x2,
  required int y,
  required int thickness,
  required img.Color color,
}) {
  img.drawLine(
    canvas,
    x1: x1,
    y1: y,
    x2: x2,
    y2: y,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  final int capRadius = thickness ~/ 2;
  img.fillCircle(canvas,
      x: x1, y: y, radius: capRadius, color: color, antialias: true);
  img.fillCircle(canvas,
      x: x2, y: y, radius: capRadius, color: color, antialias: true);
}

void _paintStroke(
  img.Image canvas,
  List<List<int>> points, {
  required img.Color color,
  required int thickness,
}) {
  final int capRadius = thickness ~/ 2;
  for (var index = 0; index < points.length - 1; index++) {
    final List<int> start = points[index];
    final List<int> end = points[index + 1];
    img.drawLine(
      canvas,
      x1: start[0],
      y1: start[1],
      x2: end[0],
      y2: end[1],
      color: color,
      thickness: thickness,
      antialias: false,
    );
  }
  for (final List<int> point in points) {
    img.fillCircle(
      canvas,
      x: point[0],
      y: point[1],
      radius: capRadius,
      color: color,
      antialias: true,
    );
  }
}

img.Color _color(int hex, {int alpha = 255}) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}

img.Color _lerpColor(int fromHex, int toHex, double t) {
  int channel(int shift) {
    final int from = (fromHex >> shift) & 0xFF;
    final int to = (toHex >> shift) & 0xFF;
    return (from + (to - from) * t).round().clamp(0, 255);
  }

  return img.ColorRgba8(
    channel(16),
    channel(8),
    channel(0),
    255,
  );
}

class _Palette {
  const _Palette({
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.glowTop,
    required this.glowBottom,
    required this.card,
    required this.shadow,
    required this.primary,
    required this.lineActive,
    required this.lineMuted,
    required this.ring,
    required this.accent,
    required this.onAccent,
  });

  final int backgroundTop;
  final int backgroundBottom;
  final int glowTop;
  final int glowBottom;
  final int card;
  final int shadow;
  final int primary;
  final int lineActive;
  final int lineMuted;
  final int ring;
  final int accent;
  final int onAccent;
}

const _Palette _tealPalette = _Palette(
  backgroundTop: 0x0E7366,
  backgroundBottom: 0x063F39,
  glowTop: 0x14897A,
  glowBottom: 0x0A5A50,
  card: 0xF7FBF5,
  shadow: 0x032F2A,
  primary: 0x006B5E,
  lineActive: 0x2F625A,
  lineMuted: 0xA9C9C1,
  ring: 0x8DB8AF,
  accent: 0xFFB951,
  onAccent: 0x073B36,
);

const _Palette _indigoPalette = _Palette(
  backgroundTop: 0x3A4A8C,
  backgroundBottom: 0x1B234E,
  glowTop: 0x4B5DA8,
  glowBottom: 0x2A376F,
  card: 0xF9F9FF,
  shadow: 0x121738,
  primary: 0x3A4A8C,
  lineActive: 0x3F4B7A,
  lineMuted: 0xB6BEDD,
  ring: 0x9AA5CE,
  accent: 0xFFC46B,
  onAccent: 0x1B234E,
);

const _Palette _plumPalette = _Palette(
  backgroundTop: 0x7A2E5A,
  backgroundBottom: 0x3E1630,
  glowTop: 0x933D70,
  glowBottom: 0x572241,
  card: 0xFFF8FB,
  shadow: 0x2B0D20,
  primary: 0x7A2E5A,
  lineActive: 0x6D3B58,
  lineMuted: 0xD5B4C7,
  ring: 0xC095AD,
  accent: 0xFFC857,
  onAccent: 0x3E1630,
);

_Palette _paletteFor(String style) {
  final String normalized = style.toLowerCase();
  if (normalized.contains('playful') || normalized.contains('warm')) {
    return _plumPalette;
  }
  if (normalized.contains('bold') ||
      normalized.contains('contrast') ||
      normalized.contains('classic')) {
    return _indigoPalette;
  }
  return _tealPalette;
}
