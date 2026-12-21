import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 29';
  final style = args.length > 1 ? args[1] : 'Modern (Material 3)';

  final seed = _stableHash('$name|$style');
  const accentPalette = [
    [242, 184, 75],
    [242, 140, 107],
    [126, 200, 227],
    [183, 156, 237],
    [242, 123, 168],
  ];
  final accentRgb = accentPalette[seed % accentPalette.length];
  final accent = img.ColorRgba8(
    accentRgb[0],
    accentRgb[1],
    accentRgb[2],
    255,
  );

  final outDir = Directory('assets/icon')..createSync(recursive: true);

  final opaque = img.Image(width: _size, height: _size, numChannels: 4);
  _drawBackground(opaque);
  _drawSymbol(opaque, accent: accent);
  File('${outDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(opaque));

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(foreground, accent: accent);
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
}

int _stableHash(String input) {
  var hash = 0x811c9dc5;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

void _drawBackground(img.Image image) {
  final top = [24, 84, 69];
  final bottom = [8, 38, 33];

  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    final r = (top[0] + (bottom[0] - top[0]) * t).round();
    final g = (top[1] + (bottom[1] - top[1]) * t).round();
    final b = (top[2] + (bottom[2] - top[2]) * t).round();
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: img.ColorRgba8(r, g, b, 255),
    );
  }

  img.fillCircle(
    image,
    x: 190,
    y: 160,
    radius: 390,
    color: img.ColorRgba8(140, 215, 185, 22),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 880,
    y: 900,
    radius: 440,
    color: img.ColorRgba8(0, 0, 0, 44),
    antialias: true,
  );
}

void _drawSymbol(img.Image image, {required img.Color accent}) {
  final tileColor = img.ColorRgba8(232, 245, 238, 255);
  final ink = img.ColorRgba8(17, 64, 54, 255);

  const tileX = 242;
  const tileY = 242;
  const tileW = 540;
  const tileH = 540;
  const tileRadius = 132;

  img.fillRect(
    image,
    x1: tileX,
    y1: tileY + 24,
    x2: tileX + tileW,
    y2: tileY + tileH + 24,
    radius: tileRadius,
    color: img.ColorRgba8(0, 0, 0, 62),
  );
  img.fillRect(
    image,
    x1: tileX,
    y1: tileY,
    x2: tileX + tileW,
    y2: tileY + tileH,
    radius: tileRadius,
    color: tileColor,
  );

  const cx = 512;
  const cy = 512;
  img.fillCircle(
    image,
    x: cx,
    y: cy,
    radius: 178,
    color: ink,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: cx,
    y: cy,
    radius: 150,
    color: tileColor,
    antialias: true,
  );

  _drawStroke(image,
      x1: 438, y1: 514, x2: 494, y2: 570, radius: 21, color: ink);
  _drawStroke(image,
      x1: 494, y1: 570, x2: 596, y2: 452, radius: 21, color: ink);

  const bx = 754;
  const by = 274;
  img.fillCircle(
    image,
    x: bx,
    y: by,
    radius: 86,
    color: ink,
    antialias: true,
  );

  const arm = 50;
  _drawStroke(
    image,
    x1: bx,
    y1: by - arm,
    x2: bx,
    y2: by + arm,
    radius: 11,
    color: accent,
  );
  _drawStroke(
    image,
    x1: bx - arm,
    y1: by,
    x2: bx + arm,
    y2: by,
    radius: 11,
    color: accent,
  );
  img.fillCircle(
    image,
    x: bx,
    y: by,
    radius: 32,
    color: accent,
    antialias: true,
  );
}

void _drawStroke(
  img.Image image, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required int radius,
  required img.Color color,
}) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final longest = dx.abs() > dy.abs() ? dx.abs() : dy.abs();
  final steps = longest * 2;
  if (steps == 0) {
    img.fillCircle(
      image,
      x: x1,
      y: y1,
      radius: radius,
      color: color,
      antialias: true,
    );
    return;
  }
  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    img.fillCircle(
      image,
      x: (x1 + dx * t).round(),
      y: (y1 + dy * t).round(),
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}
