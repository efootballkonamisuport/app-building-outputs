import 'dart:io';

import 'package:image/image.dart' as img;

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.ink,
    required this.line,
    required this.accent,
  });

  final int bgTop;
  final int bgBottom;
  final int ink;
  final int line;
  final int accent;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    bgTop: 0x0E6B6E,
    bgBottom: 0x073F44,
    ink: 0x0B4F53,
    line: 0xA6CFCB,
    accent: 0xFFB77D,
  ),
  _Palette(
    bgTop: 0x14705F,
    bgBottom: 0x0A4036,
    ink: 0x0F5749,
    line: 0xA9D6C5,
    accent: 0xFFD180,
  ),
  _Palette(
    bgTop: 0x246274,
    bgBottom: 0x103C4B,
    ink: 0x1A4D5E,
    line: 0xAFD3DF,
    accent: 0xFFC49B,
  ),
  _Palette(
    bgTop: 0x3F5D68,
    bgBottom: 0x213B46,
    ink: 0x2D4C58,
    line: 0xB4CDD6,
    accent: 0xF6B37A,
  ),
];

int _stableHash(String value) {
  var hash = 2166136261;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

img.Color _rgb(int hex, [int alpha = 255]) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}

img.Color _lerpRgb(int a, int b, double t) {
  int channel(int shift) {
    final int ca = (a >> shift) & 0xFF;
    final int cb = (b >> shift) & 0xFF;
    return (ca + (cb - ca) * t).round().clamp(0, 255);
  }

  return img.ColorRgba8(channel(16), channel(8), channel(0), 255);
}

void _drawSymbol(img.Image canvas, _Palette palette, {required bool shadow}) {
  final img.Color card = _rgb(0xF3FAF8);
  final img.Color ink = _rgb(palette.ink);
  final img.Color line = _rgb(palette.line);
  final img.Color accent = _rgb(palette.accent);

  if (shadow) {
    img.fillRect(
      canvas,
      x1: 262,
      y1: 246,
      x2: 782,
      y2: 822,
      radius: 120,
      color: _rgb(palette.ink, 70),
    );
  }

  img.fillRect(
    canvas,
    x1: 252,
    y1: 222,
    x2: 772,
    y2: 802,
    radius: 120,
    color: card,
  );

  img.fillRect(
    canvas,
    x1: 432,
    y1: 286,
    x2: 592,
    y2: 326,
    radius: 20,
    color: accent,
  );

  const List<int> rowY = <int>[430, 542, 654];
  for (int i = 0; i < rowY.length; i++) {
    final int y = rowY[i];

    img.fillCircle(
      canvas,
      x: 362,
      y: y,
      radius: 36,
      color: ink,
      antialias: true,
    );

    if (i < 2) {
      img.drawLine(
        canvas,
        x1: 346,
        y1: y,
        x2: 358,
        y2: y + 13,
        color: card,
        thickness: 11,
        antialias: true,
      );
      img.drawLine(
        canvas,
        x1: 358,
        y1: y + 13,
        x2: 380,
        y2: y - 13,
        color: card,
        thickness: 11,
        antialias: true,
      );
    } else {
      img.fillCircle(
        canvas,
        x: 362,
        y: y,
        radius: 16,
        color: card,
        antialias: true,
      );
    }

    final int lineEndX = i == 2 ? 648 : 690;
    img.fillRect(
      canvas,
      x1: 432,
      y1: y - 11,
      x2: lineEndX,
      y2: y + 11,
      radius: 11,
      color: line,
    );
  }
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load Test 23';
  final String style = args.length > 1 ? args[1] : 'Modern';

  final int seed = _stableHash('$name|$style');
  final _Palette palette = _palettes[seed % _palettes.length];

  final img.Image background = img.Image(
    width: 1024,
    height: 1024,
    numChannels: 4,
  );
  for (int y = 0; y < 1024; y++) {
    img.fillRect(
      background,
      x1: 0,
      y1: y,
      x2: 1023,
      y2: y,
      color: _lerpRgb(palette.bgTop, palette.bgBottom, y / 1023.0),
    );
  }
  img.fillCircle(
    background,
    x: 200,
    y: 150,
    radius: 330,
    color: _rgb(palette.bgTop, 90),
    antialias: true,
  );
  img.fillCircle(
    background,
    x: 884,
    y: 900,
    radius: 380,
    color: _rgb(palette.bgBottom, 120),
    antialias: true,
  );

  _drawSymbol(background, palette, shadow: true);

  final img.Image foreground = img.Image(
    width: 1024,
    height: 1024,
    numChannels: 4,
  );
  _drawSymbol(foreground, palette, shadow: false);

  Directory('assets/icon').createSync(recursive: true);
  File('assets/icon/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Wrote assets/icon/app_icon.png and app_icon_foreground.png');
}
