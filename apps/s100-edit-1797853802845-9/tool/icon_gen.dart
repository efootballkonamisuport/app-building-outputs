import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _iconSize = 1024;
const List<int> _accents = <int>[0xFFFFB74D, 0xFFFFA36C, 0xFFFFC857];

void main(List<String> args) {
  final displayName = args.isNotEmpty && args[0].trim().isNotEmpty ? args[0].trim() : 'Stress 9';
  final style = args.length > 1 && args[1].trim().isNotEmpty ? args[1].trim() : 'Modern';
  final seed = _stableHash('$displayName|$style');
  final accent = _accents[seed % _accents.length];
  final shift = ((seed >> 8) % 41) - 20;

  final opaque = _render(accent: accent, shift: shift, transparent: false);
  final foreground = _render(accent: accent, shift: shift, transparent: true);

  final directory = Directory('assets/icon');
  directory.createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(opaque));
  File('${directory.path}/app_icon_foreground.png').writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for $displayName ($style).');
}

img.Image _render({
  required int accent,
  required int shift,
  required bool transparent,
}) {
  final image = img.Image(width: _iconSize, height: _iconSize, numChannels: 4);
  if (transparent) {
    img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  } else {
    _paintBackground(image, shift);
  }
  _paintSymbol(image, accent);
  return image;
}

void _paintBackground(img.Image image, int shift) {
  const int topR = 0;
  const int topG = 77;
  const int topB = 69;
  const int bottomR = 0;
  const int bottomG = 125;
  const int bottomB = 112;

  for (var y = 0; y < _iconSize; y++) {
    final double t = y / (_iconSize - 1);
    final int r = (topR + (bottomR - topR) * t).round();
    final int g = (topG + (bottomG - topG) * t).round();
    final int b = (topB + (bottomB - topB) * t).round();
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _iconSize - 1,
      y2: y,
      color: img.ColorRgba8(r, g, b, 255),
    );
  }

  img.fillCircle(
    image,
    x: 850 + shift,
    y: 150 - shift ~/ 2,
    radius: 360,
    color: img.ColorRgba8(255, 255, 255, 22),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 150 - shift,
    y: 900 + shift ~/ 2,
    radius: 330,
    color: img.ColorRgba8(0, 40, 36, 80),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 170 + shift,
    y: 140,
    radius: 96,
    color: img.ColorRgba8(255, 255, 255, 16),
    antialias: true,
  );
  img.fillRect(
    image,
    x1: 700 + shift,
    y1: 760 - shift,
    x2: 1120,
    y2: 1180,
    radius: 200,
    color: img.ColorRgba8(255, 255, 255, 12),
  );
}

void _paintSymbol(img.Image image, int accent) {
  final card = img.ColorRgba8(0xF6, 0xFB, 0xF8, 255);
  final teal = img.ColorRgba8(0x00, 0x79, 0x6B, 255);
  final deepTeal = img.ColorRgba8(0x00, 0x69, 0x5C, 255);
  final softTeal = img.ColorRgba8(0xB7, 0xD2, 0xCB, 255);
  final paleTeal = img.ColorRgba8(0xCF, 0xE5, 0xDF, 255);
  final white = img.ColorRgba8(255, 255, 255, 255);

  const int left = 222;
  const int top = 222;
  const int right = 802;
  const int bottom = 802;
  const int corner = 112;

  img.fillRect(
    image,
    x1: left,
    y1: top + 26,
    x2: right,
    y2: bottom + 26,
    radius: corner,
    color: img.ColorRgba8(0, 35, 31, 28),
  );
  img.fillRect(
    image,
    x1: left,
    y1: top + 14,
    x2: right,
    y2: bottom + 14,
    radius: corner,
    color: img.ColorRgba8(0, 35, 31, 46),
  );
  img.fillRect(
    image,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    radius: corner,
    color: card,
  );

  img.fillCircle(image, x: 320, y: 326, radius: 24, color: _color(accent), antialias: true);
  img.fillRect(image, x1: 362, y1: 302, x2: 664, y2: 350, radius: 24, color: paleTeal);

  const List<int> rowCenters = <int>[448, 574, 700];
  const List<int> rowBarEnds = <int>[704, 664, 684];
  for (var index = 0; index < rowCenters.length; index++) {
    final int cy = rowCenters[index];
    final bool done = index < 2;
    if (done) {
      img.fillCircle(image, x: 326, y: cy, radius: 44, color: teal, antialias: true);
      _paintCheck(image, cx: 326, cy: cy, color: white);
    } else {
      img.fillCircle(image, x: 326, y: cy, radius: 44, color: softTeal, antialias: true);
      img.fillCircle(image, x: 326, y: cy, radius: 31, color: card, antialias: true);
    }
    img.fillRect(
      image,
      x1: 414,
      y1: cy - 20,
      x2: rowBarEnds[index],
      y2: cy + 20,
      radius: 20,
      color: done ? deepTeal : softTeal,
    );
  }

  const int badgeX = 772;
  const int badgeY = 266;
  img.fillCircle(
    image,
    x: badgeX,
    y: badgeY,
    radius: 62,
    color: _color(accent),
    antialias: true,
  );
  _paintSparkle(image, cx: badgeX, cy: badgeY, outer: 30, inner: 9, color: white);
}

void _paintCheck(
  img.Image image, {
  required int cx,
  required int cy,
  required img.Color color,
}) {
  const int thickness = 18;
  final List<(int, int)> points = <(int, int)>[
    (cx - 21, cy),
    (cx - 7, cy + 14),
    (cx + 22, cy - 15),
  ];

  for (var index = 0; index < points.length - 1; index++) {
    img.drawLine(
      image,
      x1: points[index].$1,
      y1: points[index].$2,
      x2: points[index + 1].$1,
      y2: points[index + 1].$2,
      color: color,
      thickness: thickness,
      antialias: true,
    );
  }
  for (final (int x, int y) in points) {
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: thickness ~/ 2,
      color: color,
      antialias: true,
    );
  }
}

void _paintSparkle(
  img.Image image, {
  required int cx,
  required int cy,
  required double outer,
  required double inner,
  required img.Color color,
}) {
  final List<img.Point> vertices = <img.Point>[];
  for (var index = 0; index < 8; index++) {
    final double angle = -math.pi / 2 + index * math.pi / 4;
    final double radius = index.isEven ? outer : inner;
    vertices.add(
      img.Point(
        cx + math.cos(angle) * radius,
        cy + math.sin(angle) * radius,
      ),
    );
  }
  img.fillPolygon(image, vertices: vertices, color: color);
}

img.ColorRgba8 _color(int rgb, [int alpha = 255]) {
  return img.ColorRgba8(
    (rgb >> 16) & 0xFF,
    (rgb >> 8) & 0xFF,
    rgb & 0xFF,
    alpha,
  );
}

int _stableHash(String value) {
  var hash = 0x811C9DC5;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}
