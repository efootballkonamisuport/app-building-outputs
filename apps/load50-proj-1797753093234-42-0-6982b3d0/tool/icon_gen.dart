import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _logicalSize = 1024;
const int _scale = 2;
const int _canvasSize = _logicalSize * _scale;

int _p(num value) => (value * _scale).round();

class _Palette {
  const _Palette({
    required this.top,
    required this.bottom,
    required this.check,
    required this.accent,
  });

  final List<int> top;
  final List<int> bottom;
  final List<int> check;
  final List<int> accent;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    top: <int>[62, 133, 119],
    bottom: <int>[31, 79, 70],
    check: <int>[47, 111, 98],
    accent: <int>[224, 164, 88],
  ),
  _Palette(
    top: <int>[58, 124, 165],
    bottom: <int>[30, 69, 96],
    check: <int>[44, 96, 127],
    accent: <int>[224, 138, 79],
  ),
  _Palette(
    top: <int>[91, 138, 90],
    bottom: <int>[44, 79, 58],
    check: <int>[59, 107, 74],
    accent: <int>[224, 164, 88],
  ),
];

int _stableHash(String value) {
  int hash = 2166136261;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

img.ColorRgba8 _rgb(List<int> c, [int alpha = 255]) =>
    img.ColorRgba8(c[0], c[1], c[2], alpha);

img.ColorRgba8 _lerp(List<int> a, List<int> b, double t) {
  int mix(int x, int y) => (x + (y - x) * t).round();
  return img.ColorRgba8(mix(a[0], b[0]), mix(a[1], b[1]), mix(a[2], b[2]), 255);
}

void _drawBackground(img.Image canvas, _Palette palette) {
  for (int y = 0; y < canvas.height; y++) {
    final double t = y / (canvas.height - 1);
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: canvas.width - 1,
      y2: y,
      color: _lerp(palette.top, palette.bottom, t),
    );
  }

  img.fillCircle(
    canvas,
    x: _p(230),
    y: _p(190),
    radius: _p(330),
    color: img.ColorRgba8(255, 255, 255, 20),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: _p(870),
    y: _p(910),
    radius: _p(430),
    color: img.ColorRgba8(0, 0, 0, 26),
    antialias: true,
  );
}

void _drawSymbol(img.Image canvas, _Palette palette, {required bool shadow}) {
  if (shadow) {
    img.fillRect(
      canvas,
      x1: _p(294),
      y1: _p(304),
      x2: _p(754),
      y2: _p(764),
      radius: _p(126),
      color: img.ColorRgba8(0, 0, 0, 38),
    );
  }

  img.fillRect(
    canvas,
    x1: _p(282),
    y1: _p(282),
    x2: _p(742),
    y2: _p(742),
    radius: _p(126),
    color: img.ColorRgba8(255, 255, 255, 255),
  );

  final img.ColorRgba8 checkRgb = _rgb(palette.check);
  final img.ColorRgba8 accentRgb = _rgb(palette.accent);

  void stroke(int x1, int y1, int x2, int y2) {
    final double dx = (x2 - x1).toDouble();
    final double dy = (y2 - y1).toDouble();
    final double distance = math.sqrt(dx * dx + dy * dy);
    final int steps = math.max(1, (distance / 3).ceil());
    for (int i = 0; i <= steps; i++) {
      final double t = i / steps;
      img.fillCircle(
        canvas,
        x: _p(x1 + dx * t),
        y: _p(y1 + dy * t),
        radius: _p(30),
        color: checkRgb,
        antialias: true,
      );
    }
  }

  stroke(392, 516, 478, 602);
  stroke(478, 602, 640, 420);

  img.fillCircle(
    canvas,
    x: _p(714),
    y: _p(310),
    radius: _p(46),
    color: accentRgb,
    antialias: true,
  );
}

img.Image _render(_Palette palette, {required bool transparent}) {
  final img.Image canvas = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );

  if (!transparent) {
    _drawBackground(canvas, palette);
  }
  _drawSymbol(canvas, palette, shadow: !transparent);

  return img.copyResize(
    canvas,
    width: _logicalSize,
    height: _logicalSize,
    interpolation: img.Interpolation.average,
  );
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int seed = _stableHash('$name|$style');
  final _Palette palette = _palettes[seed % _palettes.length];

  final Directory outDir = Directory('assets/icon');
  if (!outDir.existsSync()) {
    outDir.createSync(recursive: true);
  }

  final img.Image icon = _render(palette, transparent: false);
  final img.Image foreground = _render(palette, transparent: true);

  File('${outDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
}
