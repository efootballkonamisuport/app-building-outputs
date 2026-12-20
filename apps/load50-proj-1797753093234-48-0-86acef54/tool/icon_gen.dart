import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _outputSize = 1024;
const int _supersample = 2;
const int _canvasSize = _outputSize * _supersample;

class _Palette {
  const _Palette({
    required this.background,
    required this.blobA,
    required this.blobB,
    required this.track,
    required this.accent,
  });

  final int background;
  final int blobA;
  final int blobB;
  final int track;
  final int accent;
}

const List<_Palette> _palettes = [
  _Palette(
    background: 0x312E81,
    blobA: 0x4338CA,
    blobB: 0x3730A3,
    track: 0x8B86F5,
    accent: 0xFFC857,
  ),
  _Palette(
    background: 0x0E4749,
    blobA: 0x146C6A,
    blobB: 0x0B3B3D,
    track: 0x6FC7C0,
    accent: 0xFFD166,
  ),
  _Palette(
    background: 0x3B2A6B,
    blobA: 0x5B3FA8,
    blobB: 0x2E2157,
    track: 0xA79BEF,
    accent: 0xFF9F68,
  ),
];

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
      'Usage: dart run tool/icon_gen.dart <display-name> <design-style>',
    );
    exitCode = 64;
    return;
  }

  final displayName = args[0];
  final designStyle = args[1];
  final palette = _pickPalette(displayName, designStyle);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  final fullIcon = _renderFullIcon(palette);
  final foregroundIcon = _renderForegroundIcon(palette);

  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(fullIcon));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foregroundIcon));

  stdout.writeln(
    'Generated launcher icons for "$displayName" ($designStyle) '
    'using palette ${_palettes.indexOf(palette) + 1}.',
  );
}

_Palette _pickPalette(String displayName, String designStyle) {
  final style = designStyle.toLowerCase();
  if (style.contains('modern') ||
      style.contains('material') ||
      style.contains('m3')) {
    return _palettes.first;
  }
  final hash = _stableHash('$displayName|$designStyle');
  return _palettes[hash % _palettes.length];
}

int _stableHash(String input) {
  var hash = 2166136261;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

img.Image _renderFullIcon(_Palette palette) {
  final image = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  img.fill(image, color: _rgb(palette.background));

  _fillCircle(image, 790, 240, 560, _rgb(palette.blobA));
  _fillCircle(image, 190, 900, 520, _rgb(palette.blobB));

  _drawSymbol(
    image,
    cx: _canvasSize / 2,
    cy: _canvasSize / 2,
    scale: _supersample.toDouble(),
    palette: palette,
  );
  return _downsample(image, _outputSize);
}

img.Image _renderForegroundIcon(_Palette palette) {
  final image = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));

  final center = _canvasSize / 2;
  _fillCircle(
    image,
    center,
    center,
    330 * _supersample.toDouble(),
    _rgb(palette.background),
  );

  const safeRingRadius = 244.0;
  const fullRingRadius = 310.0;
  final scale = _supersample * (safeRingRadius / fullRingRadius);

  _drawSymbol(
    image,
    cx: center,
    cy: center,
    scale: scale,
    palette: palette,
  );
  return _downsample(image, _outputSize);
}

void _drawSymbol(
  img.Image image, {
  required double cx,
  required double cy,
  required double scale,
  required _Palette palette,
}) {
  final ringRadius = 310 * scale;
  final ringWidth = 84 * scale;
  final white = _rgb(0xFFFFFF);
  final track = _rgb(palette.track);
  final accent = _rgb(palette.accent);

  _strokeArc(image, cx, cy, ringRadius, ringWidth, 0, math.pi * 2, track);
  _strokeArc(
    image,
    cx,
    cy,
    ringRadius,
    ringWidth,
    -math.pi / 2,
    math.pi * 1.5,
    white,
  );

  final check = <_Point>[
    _Point(cx - 130 * scale, cy + 8 * scale),
    _Point(cx - 38 * scale, cy + 102 * scale),
    _Point(cx + 148 * scale, cy - 108 * scale),
  ];
  _strokePolyline(image, check, 88 * scale, white);

  _fillStar(
    image,
    cx + 258 * scale,
    cy - 258 * scale,
    42 * scale,
    13 * scale,
    accent,
  );
}

img.Color _rgb(int rgb) => img.ColorRgba8(
      (rgb >> 16) & 0xFF,
      (rgb >> 8) & 0xFF,
      rgb & 0xFF,
      255,
    );

void _fillCircle(
  img.Image image,
  double x,
  double y,
  double radius,
  img.Color color,
) {
  img.fillCircle(
    image,
    x: x.round(),
    y: y.round(),
    radius: radius.round(),
    color: color,
  );
}

void _strokeArc(
  img.Image image,
  double cx,
  double cy,
  double radius,
  double width,
  double startAngle,
  double sweepAngle,
  img.Color color,
) {
  final halfWidth = width / 2;
  final arcLength = (radius * sweepAngle).abs();
  final steps = math.max(2, (arcLength / (halfWidth * 0.25)).ceil());
  for (var step = 0; step <= steps; step++) {
    final angle = startAngle + sweepAngle * (step / steps);
    _fillCircle(
      image,
      cx + radius * math.cos(angle),
      cy + radius * math.sin(angle),
      halfWidth,
      color,
    );
  }
}

void _strokePolyline(
  img.Image image,
  List<_Point> points,
  double width,
  img.Color color,
) {
  final halfWidth = width / 2;
  for (var index = 0; index < points.length - 1; index++) {
    final a = points[index];
    final b = points[index + 1];
    final dx = b.x - a.x;
    final dy = b.y - a.y;
    final distance = math.sqrt(dx * dx + dy * dy);
    final steps = math.max(1, (distance / (halfWidth * 0.25)).ceil());
    for (var step = 0; step <= steps; step++) {
      final t = step / steps;
      _fillCircle(image, a.x + dx * t, a.y + dy * t, halfWidth, color);
    }
  }
}

void _fillStar(
  img.Image image,
  double cx,
  double cy,
  double outerRadius,
  double innerRadius,
  img.Color color,
) {
  final vertices = <img.Point>[];
  for (var index = 0; index < 8; index++) {
    final angle = -math.pi / 2 + index * math.pi / 4;
    final radius = index.isEven ? outerRadius : innerRadius;
    vertices.add(
      img.Point(
        cx + radius * math.cos(angle),
        cy + radius * math.sin(angle),
      ),
    );
  }
  img.fillPolygon(image, vertices: vertices, color: color);
}

img.Image _downsample(img.Image source, int size) {
  final destination = img.Image(width: size, height: size, numChannels: 4);
  final factor = source.width ~/ size;
  final pixel = img.PixelUint8.image(source);
  final sampleCount = factor * factor;

  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      var red = 0.0;
      var green = 0.0;
      var blue = 0.0;
      var alpha = 0.0;
      for (var sy = 0; sy < factor; sy++) {
        for (var sx = 0; sx < factor; sx++) {
          source.getPixel(x * factor + sx, y * factor + sy, pixel);
          final a = pixel.a.toDouble();
          red += pixel.r.toDouble() * a;
          green += pixel.g.toDouble() * a;
          blue += pixel.b.toDouble() * a;
          alpha += a;
        }
      }
      if (alpha == 0) {
        destination.setPixelRgba(x, y, 0, 0, 0, 0);
      } else {
        destination.setPixelRgba(
          x,
          y,
          red / alpha,
          green / alpha,
          blue / alpha,
          alpha / sampleCount,
        );
      }
    }
  }
  return destination;
}

class _Point {
  const _Point(this.x, this.y);

  final double x;
  final double y;
}
