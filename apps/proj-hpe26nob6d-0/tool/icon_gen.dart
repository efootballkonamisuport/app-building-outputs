import 'dart:io';

import 'package:image/image.dart' as img;

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.bgGlow,
    required this.bgDeep,
    required this.symbol,
    required this.facet,
    required this.accent,
    required this.accentInk,
  });

  final int bgTop;
  final int bgBottom;
  final int bgGlow;
  final int bgDeep;
  final int symbol;
  final int facet;
  final int accent;
  final int accentInk;
}

_Palette _paletteFor(String style) {
  final normalized = style.toLowerCase();
  if (normalized.contains('dark') || normalized.contains('night')) {
    return const _Palette(
      bgTop: 0xFF0B4F4B,
      bgBottom: 0xFF042A28,
      bgGlow: 0xFF0F6B65,
      bgDeep: 0xFF021F1E,
      symbol: 0xFFF7FFFD,
      facet: 0xFF06433F,
      accent: 0xFFFFC857,
      accentInk: 0xFF06433F,
    );
  }
  if (normalized.contains('light') || normalized.contains('pastel')) {
    return const _Palette(
      bgTop: 0xFF16A496,
      bgBottom: 0xFF0A766E,
      bgGlow: 0xFF4BD0C1,
      bgDeep: 0xFF08655F,
      symbol: 0xFFFFFFFF,
      facet: 0xFF075E58,
      accent: 0xFFFFD166,
      accentInk: 0xFF06433F,
    );
  }
  return const _Palette(
    bgTop: 0xFF118C80,
    bgBottom: 0xFF085D58,
    bgGlow: 0xFF2BB8A8,
    bgDeep: 0xFF064B47,
    symbol: 0xFFFFFFFF,
    facet: 0xFF075E5A,
    accent: 0xFFFFC857,
    accentInk: 0xFF06433F,
  );
}

img.Color _c(int argb) {
  return img.ColorRgba8(
    (argb >> 16) & 0xFF,
    (argb >> 8) & 0xFF,
    argb & 0xFF,
    (argb >> 24) & 0xFF,
  );
}

int _withAlpha(int rgb, int alpha) => (alpha << 24) | (rgb & 0xFFFFFF);

int _lerpChannel(int a, int b, double t) => (a + (b - a) * t).round();

void _drawBackground(img.Image canvas, _Palette palette) {
  final size = canvas.width;
  const bands = 128;
  for (var i = 0; i < bands; i++) {
    final t = i / (bands - 1);
    final color = img.ColorRgba8(
      _lerpChannel(
          (palette.bgTop >> 16) & 0xFF, (palette.bgBottom >> 16) & 0xFF, t),
      _lerpChannel(
          (palette.bgTop >> 8) & 0xFF, (palette.bgBottom >> 8) & 0xFF, t),
      _lerpChannel(palette.bgTop & 0xFF, palette.bgBottom & 0xFF, t),
      255,
    );
    final y1 = (i * size / bands).floor();
    final y2 = (((i + 1) * size / bands).ceil()) - 1;
    img.fillRect(
      canvas,
      x1: 0,
      y1: y1,
      x2: size - 1,
      y2: y2,
      color: color,
    );
  }

  final s = size / 1024.0;
  int u(num value) => (value * s).round();

  img.fillCircle(
    canvas,
    x: u(830),
    y: u(165),
    radius: u(555),
    color: _c(_withAlpha(palette.bgGlow, 0xB8)),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: u(160),
    y: u(875),
    radius: u(505),
    color: _c(_withAlpha(palette.bgDeep, 0xD0)),
    antialias: true,
  );
  img.fillPolygon(
    canvas,
    vertices: [
      img.Point(0, u(640)),
      img.Point(size - 1, u(305)),
      img.Point(size - 1, u(455)),
      img.Point(0, u(790)),
    ],
    color: _c(_withAlpha(palette.bgGlow, 0x44)),
  );

  img.fillCircle(
    canvas,
    x: u(238),
    y: u(252),
    radius: u(21),
    color: _c(_withAlpha(palette.accent, 0xE6)),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: u(812),
    y: u(238),
    radius: u(12),
    color: _c(0xCCFFFFFF),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: u(205),
    y: u(742),
    radius: u(14),
    color: _c(_withAlpha(palette.accent, 0xCC)),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: u(846),
    y: u(808),
    radius: u(9),
    color: _c(0x99FFFFFF),
    antialias: true,
  );
}

void _drawTopUpGem(img.Image canvas, _Palette palette) {
  final s = canvas.width / 1024.0;
  int u(num value) => (value * s).round();
  img.Point p(num x, num y) => img.Point(u(x), u(y));

  final symbol = _c(palette.symbol);
  final facet = _c(palette.facet);
  final accent = _c(palette.accent);
  final accentInk = _c(palette.accentInk);
  final stroke = u(17);

  img.fillPolygon(
    canvas,
    vertices: [
      p(396, 326),
      p(644, 326),
      p(768, 474),
      p(520, 812),
      p(272, 474),
    ],
    color: _c(0x33000000),
  );

  img.fillPolygon(
    canvas,
    vertices: [
      p(388, 300),
      p(636, 300),
      p(760, 448),
      p(512, 784),
      p(264, 448),
    ],
    color: symbol,
  );

  img.drawLine(
    canvas,
    x1: u(264),
    y1: u(448),
    x2: u(760),
    y2: u(448),
    color: facet,
    thickness: stroke,
    antialias: true,
  );
  img.drawLine(
    canvas,
    x1: u(388),
    y1: u(300),
    x2: u(456),
    y2: u(448),
    color: facet,
    thickness: stroke,
    antialias: true,
  );
  img.drawLine(
    canvas,
    x1: u(636),
    y1: u(300),
    x2: u(568),
    y2: u(448),
    color: facet,
    thickness: stroke,
    antialias: true,
  );
  img.drawLine(
    canvas,
    x1: u(512),
    y1: u(300),
    x2: u(512),
    y2: u(448),
    color: facet,
    thickness: stroke,
    antialias: true,
  );
  img.drawLine(
    canvas,
    x1: u(456),
    y1: u(448),
    x2: u(512),
    y2: u(784),
    color: facet,
    thickness: stroke,
    antialias: true,
  );
  img.drawLine(
    canvas,
    x1: u(568),
    y1: u(448),
    x2: u(512),
    y2: u(784),
    color: facet,
    thickness: stroke,
    antialias: true,
  );

  img.fillCircle(
    canvas,
    x: u(702),
    y: u(698),
    radius: u(126),
    color: facet,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: u(702),
    y: u(698),
    radius: u(106),
    color: accent,
    antialias: true,
  );

  img.fillRect(
    canvas,
    x1: u(686),
    y1: u(690),
    x2: u(718),
    y2: u(758),
    radius: u(8),
    color: accentInk,
  );
  img.fillPolygon(
    canvas,
    vertices: [
      p(702, 630),
      p(762, 700),
      p(642, 700),
    ],
    color: accentInk,
  );
}

img.Image _render(_Palette palette, {required bool withBackground}) {
  final canvas = img.Image(width: 2048, height: 2048, numChannels: 4);
  img.fill(
    canvas,
    color: withBackground ? _c(palette.bgBottom) : img.ColorRgba8(0, 0, 0, 0),
  );
  if (withBackground) {
    _drawBackground(canvas, palette);
  }
  _drawTopUpGem(canvas, palette);
  return img.copyResize(
    canvas,
    width: 1024,
    height: 1024,
    interpolation: img.Interpolation.average,
  );
}

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0] : 'GameTopUp Sudan';
  final style = args.length > 1 ? args[1] : 'modern';
  final palette = _paletteFor(style);

  final outputDirectory = Directory('assets/icon');
  if (!outputDirectory.existsSync()) {
    outputDirectory.createSync(recursive: true);
  }

  final fullIcon = _render(palette, withBackground: true);
  final foreground = _render(palette, withBackground: false);

  File('assets/icon/app_icon.png')..writeAsBytesSync(img.encodePng(fullIcon));
  File('assets/icon/app_icon_foreground.png')
    ..writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated launcher icons for $displayName (style: $style) in assets/icon/.',
  );
}
