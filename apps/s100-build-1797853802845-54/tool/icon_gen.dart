import 'dart:io';

import 'package:image/image.dart' as img;

class _Palette {
  const _Palette(
    this.backgroundTop,
    this.backgroundBottom,
    this.glow,
    this.accent,
    this.bar,
    this.ink,
  );

  final int backgroundTop;
  final int backgroundBottom;
  final int glow;
  final int accent;
  final int bar;
  final int ink;
}

const List<_Palette> _palettes = [
  _Palette(0x0E3B2E, 0x1B6B53, 0x2FA37C, 0xA7F3D0, 0xD1FAE5, 0x0E3B2E),
  _Palette(0x0B2F33, 0x165E63, 0x2A9D9A, 0xA5F3EC, 0xD5FBF6, 0x0B2F33),
  _Palette(0x0C3B2A, 0x1F6E4A, 0x37A36B, 0xC8F5B4, 0xE6FBD9, 0x0C3B2A),
  _Palette(0x132A1E, 0x2D5E44, 0x4C9A74, 0xB8E6C8, 0xDDF6E5, 0x132A1E),
  _Palette(0x0D2B3E, 0x1C5A73, 0x2F9AB8, 0xB3E5FC, 0xDBF4FE, 0x0D2B3E),
  _Palette(0x1E2E10, 0x476321, 0x7D9A3A, 0xD9F99D, 0xEFFCD0, 0x1E2E10),
];

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 54';
  final style = args.length > 1 ? args[1] : 'modern';
  final hash = _stableHash('$name|$style');
  final palette = _palettes[hash % _palettes.length];

  final directory = Directory('assets/icon')..createSync(recursive: true);
  final icon = _render(palette, hash, opaque: true);
  final foreground = _render(palette, hash, opaque: false);

  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln('Wrote launcher icons for "$name" in style "$style".');
}

int _stableHash(String value) {
  var hash = 2166136261;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0xFFFFFFFF;
  }
  return hash;
}

img.Image _render(_Palette palette, int hash, {required bool opaque}) {
  final image = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));

  if (opaque) {
    final top = _rgb(palette.backgroundTop);
    final bottom = _rgb(palette.backgroundBottom);
    for (var y = 0; y < 1024; y++) {
      img.fillRect(
        image,
        x1: 0,
        y1: y,
        x2: 1023,
        y2: y,
        color: _mix(top, bottom, y / 1023),
        alphaBlend: false,
      );
    }
    final offset = (hash % 3 - 1) * 24;
    img.fillCircle(
      image,
      x: 812 + offset,
      y: 220,
      radius: 290,
      color: _rgba(palette.glow, 54),
      antialias: true,
    );
    img.fillCircle(
      image,
      x: 196 - offset,
      y: 844,
      radius: 340,
      color: _rgba(palette.glow, 38),
      antialias: true,
    );
    img.fillRect(
      image,
      x1: 258,
      y1: 278,
      x2: 766,
      y2: 746,
      radius: 132,
      color: _rgba(0xFFFFFF, 18),
    );
  }

  final accent = _rgb(palette.accent);
  final bar = _rgb(palette.bar);
  final ink = _rgb(palette.ink);
  final mutedBar = _rgba(palette.bar, 112);

  const circleX = 380;
  const rows = [380, 512, 644];
  const barStart = 456;

  for (var i = 0; i < 2; i++) {
    final cy = rows[i];
    img.fillCircle(
      image,
      x: circleX,
      y: cy,
      radius: 42,
      color: accent,
      antialias: true,
    );
    _drawCheck(image, circleX, cy, ink);
    _drawBar(image, barStart, cy, 704 - i * 26, 22, bar);
  }

  final thirdY = rows[2];
  for (var radius = 41; radius >= 32; radius--) {
    img.drawCircle(
      image,
      x: circleX,
      y: thirdY,
      radius: radius,
      color: accent,
      antialias: true,
    );
  }
  img.fillCircle(
    image,
    x: circleX,
    y: thirdY,
    radius: 8,
    color: accent,
    antialias: true,
  );
  img.fillRect(
    image,
    x1: barStart,
    y1: thirdY - 22,
    x2: 704,
    y2: thirdY + 22,
    radius: 22,
    color: mutedBar,
  );

  return image;
}

void _drawBar(
  img.Image image,
  int x1,
  int centerY,
  int x2,
  int halfHeight,
  img.Color color,
) {
  img.fillCircle(
    image,
    x: x1 + halfHeight,
    y: centerY,
    radius: halfHeight,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x2 - halfHeight,
    y: centerY,
    radius: halfHeight,
    color: color,
    antialias: true,
  );
  img.fillRect(
    image,
    x1: x1 + halfHeight - 1,
    y1: centerY - halfHeight,
    x2: x2 - halfHeight + 1,
    y2: centerY + halfHeight,
    color: color,
  );
}

void _drawCheck(img.Image image, int cx, int cy, img.Color color) {
  const p1x = -17;
  const p1y = 1;
  const p2x = -3;
  const p2y = 15;
  const p3x = 19;
  const p3y = -14;

  img.drawLine(
    image,
    x1: cx + p1x,
    y1: cy + p1y,
    x2: cx + p2x,
    y2: cy + p2y,
    color: color,
    thickness: 11,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: cx + p2x,
    y1: cy + p2y,
    x2: cx + p3x,
    y2: cy + p3y,
    color: color,
    thickness: 11,
    antialias: true,
  );
  img.fillCircle(image,
      x: cx + p1x, y: cy + p1y, radius: 5, color: color, antialias: true);
  img.fillCircle(image,
      x: cx + p2x, y: cy + p2y, radius: 5, color: color, antialias: true);
  img.fillCircle(image,
      x: cx + p3x, y: cy + p3y, radius: 5, color: color, antialias: true);
}

img.ColorRgba8 _rgb(int hex) {
  return img.ColorRgba8((hex >> 16) & 0xFF, (hex >> 8) & 0xFF, hex & 0xFF, 255);
}

img.ColorRgba8 _rgba(int hex, int alpha) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}

img.ColorRgba8 _mix(img.ColorRgba8 a, img.ColorRgba8 b, double t) {
  return img.ColorRgba8(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
    255,
  );
}
