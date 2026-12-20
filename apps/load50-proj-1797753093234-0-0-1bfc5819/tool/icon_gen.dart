import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.card,
    required this.accent,
    required this.accentSoft,
    required this.ink,
    required this.inkSoft,
  });

  final int bgTop;
  final int bgBottom;
  final int card;
  final int accent;
  final int accentSoft;
  final int ink;
  final int inkSoft;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    bgTop: 0x073F39,
    bgBottom: 0x0E6B5E,
    card: 0xF3FBF7,
    accent: 0x0E6B5E,
    accentSoft: 0x9CCFC4,
    ink: 0x0B3B35,
    inkSoft: 0xD7E8E2,
  ),
  _Palette(
    bgTop: 0x1B2044,
    bgBottom: 0x3E4A8F,
    card: 0xF7F6FE,
    accent: 0x4E5AA8,
    accentSoft: 0xB9BEE8,
    ink: 0x262C5C,
    inkSoft: 0xDDE0F4,
  ),
  _Palette(
    bgTop: 0x23361B,
    bgBottom: 0x4F7A3A,
    card: 0xF7FBF2,
    accent: 0x4F7A3A,
    accentSoft: 0xBBD3A9,
    ink: 0x2C4421,
    inkSoft: 0xE0EBD6,
  ),
  _Palette(
    bgTop: 0x4A2318,
    bgBottom: 0x9C4F2F,
    card: 0xFFF7F2,
    accent: 0xA8552F,
    accentSoft: 0xE7BFA9,
    ink: 0x5B2B1A,
    inkSoft: 0xF0D9CC,
  ),
];

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
      'Usage: dart run tool/icon_gen.dart <display name> <style>',
    );
    exitCode = 1;
    return;
  }

  final seed = _hash('${args[0]}|${args[1]}');
  final palette = _paletteFor(args[1]);

  final opaque = _background(palette, seed);
  _drawSymbol(opaque, palette, shadow: true);
  _write('assets/icon/app_icon.png', opaque);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  _drawSymbol(foreground, palette, shadow: false);
  _write('assets/icon/app_icon_foreground.png', foreground);
}

_Palette _paletteFor(String style) {
  final value = style.toLowerCase();
  if (value.contains('forest') || value.contains('natural')) {
    return _palettes[2];
  }
  if (value.contains('warm') || value.contains('terracotta')) {
    return _palettes[3];
  }
  if (value.contains('indigo') || value.contains('night')) {
    return _palettes[1];
  }
  return _palettes.first;
}

img.Image _background(_Palette palette, int seed) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    final color = _lerpRgb(palette.bgTop, palette.bgBottom, t);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: _rgb(color),
    );
  }

  final glowX = 190 + (seed % 90);
  img.fillCircle(
    image,
    x: glowX,
    y: 170,
    radius: 310,
    color: _rgb(palette.accentSoft, 30),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: _size - 150,
    y: _size - 110,
    radius: 360,
    color: _rgb(palette.accentSoft, 24),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: _size - 210,
    y: 190,
    radius: 26,
    color: _rgb(palette.accentSoft, 90),
    antialias: true,
  );

  return image;
}

void _drawSymbol(img.Image image, _Palette palette, {required bool shadow}) {
  const left = 216;
  const top = 216;
  const right = 808;
  const bottom = 808;
  const radius = 156;

  if (shadow) {
    img.fillRect(
      image,
      x1: left,
      y1: top + 28,
      x2: right,
      y2: bottom + 28,
      radius: radius,
      color: _rgb(palette.ink, 96),
    );
  }

  img.fillRect(
    image,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    radius: radius,
    color: _rgb(palette.card),
  );

  const rows = <int>[340, 500, 660];
  for (var index = 0; index < rows.length; index++) {
    final rowY = rows[index];
    final done = index < 2;
    _drawRow(image, palette, rowY, done);
  }

  img.fillCircle(
    image,
    x: 752,
    y: 278,
    radius: 18,
    color: _rgb(palette.accentSoft),
    antialias: true,
  );
}

void _drawRow(img.Image image, _Palette palette, int centerY, bool done) {
  const boxLeft = 296;
  const boxSize = 72;
  final boxTop = centerY - boxSize ~/ 2;

  if (done) {
    img.fillRect(
      image,
      x1: boxLeft,
      y1: boxTop,
      x2: boxLeft + boxSize,
      y2: boxTop + boxSize,
      radius: 22,
      color: _rgb(palette.accent),
    );
    _drawCheck(
      image,
      boxLeft + 18,
      boxTop + 38,
      boxLeft + 31,
      boxTop + 51,
      boxLeft + 55,
      boxTop + 24,
      _rgb(palette.card),
    );
  } else {
    img.fillRect(
      image,
      x1: boxLeft,
      y1: boxTop,
      x2: boxLeft + boxSize,
      y2: boxTop + boxSize,
      radius: 22,
      color: _rgb(palette.accentSoft),
    );
    img.fillRect(
      image,
      x1: boxLeft + 8,
      y1: boxTop + 8,
      x2: boxLeft + boxSize - 8,
      y2: boxTop + boxSize - 8,
      radius: 15,
      color: _rgb(palette.card),
    );
  }

  img.fillRect(
    image,
    x1: 404,
    y1: centerY - 17,
    x2: done ? 712 : 656,
    y2: centerY + 17,
    radius: 17,
    color: _rgb(done ? palette.accentSoft : palette.inkSoft),
  );

  if (done) {
    img.fillCircle(
      image,
      x: 744,
      y: centerY,
      radius: 11,
      color: _rgb(palette.accentSoft),
      antialias: true,
    );
  }
}

void _drawCheck(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  int x3,
  int y3,
  img.Color color,
) {
  const thickness = 11;
  img.drawLine(
    image,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: x2,
    y1: y2,
    x2: x3,
    y2: y3,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  for (final point in <List<int>>[
    <int>[x1, y1],
    <int>[x2, y2],
    <int>[x3, y3],
  ]) {
    img.fillCircle(
      image,
      x: point[0],
      y: point[1],
      radius: thickness ~/ 2,
      color: color,
      antialias: true,
    );
  }
}

void _write(String path, img.Image image) {
  final file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(img.encodePng(image));
}

img.Color _rgb(int hex, [int alpha = 255]) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}

int _lerpRgb(int from, int to, double t) {
  int channel(int shift) {
    final a = (from >> shift) & 0xFF;
    final b = (to >> shift) & 0xFF;
    return (a + (b - a) * t).round();
  }

  return (channel(16) << 16) | (channel(8) << 8) | channel(0);
}

int _hash(String value) {
  var hash = 0x811C9DC5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}
