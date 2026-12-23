import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _finalSize = 1024;
const int _scale = 3;
const int _hiSize = _finalSize * _scale;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'مكتبة النص';
  final style = args.length > 1 ? args[1] : 'modern';
  final seed = _stableHash('$name|$style');

  final background = _buildBackground(seed);
  final foregroundHi = _buildForeground(seed);
  final foreground = img.copyResize(
    foregroundHi,
    width: _finalSize,
    height: _finalSize,
    interpolation: img.Interpolation.average,
  );

  final appIcon = background.clone();
  img.compositeImage(
    appIcon,
    foreground,
    dstX: 0,
    dstY: 0,
    blend: img.BlendMode.alpha,
  );

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(
    img.encodePng(appIcon),
  );
  File('${directory.path}/app_icon_foreground.png').writeAsBytesSync(
    img.encodePng(foreground),
  );
}

int _stableHash(String input) {
  var hash = 0x811C9DC5;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

int _s(num base) => (base * _scale).round();

img.Color _rgba(int r, int g, int b, [int a = 255]) =>
    img.ColorRgba8(r, g, b, a);

double _lerp(double a, double b, double t) => a + (b - a) * t;

img.Image _buildBackground(int seed) {
  final image = img.Image(width: _finalSize, height: _finalSize, numChannels: 4);
  final offsetX = ((seed & 0x1F) - 16).toDouble();
  final offsetY = (((seed >> 5) & 0x1F) - 16).toDouble();
  final centerX = 512 + offsetX;
  final centerY = 478 + offsetY;
  const ringRadius = 324.0;

  for (var y = 0; y < _finalSize; y++) {
    final ty = y / (_finalSize - 1);
    for (var x = 0; x < _finalSize; x++) {
      final tx = x / (_finalSize - 1);
      final t = (tx * 0.34 + ty * 0.66).clamp(0.0, 1.0);
      var r = _lerp(12, 5, t);
      var g = _lerp(59, 30, t);
      var b = _lerp(52, 27, t);

      final dx = x - centerX;
      final dy = y - centerY;
      final distance = math.sqrt(dx * dx + dy * dy);
      final glow = math.exp(-(distance * distance) / (2 * 238 * 238)) * 0.62;
      r = _lerp(r, 34, glow);
      g = _lerp(g, 112, glow);
      b = _lerp(b, 94, glow);

      final ring = (1 - (distance - ringRadius).abs() / 2.4).clamp(0.0, 1.0);
      if (ring > 0) {
        r = _lerp(r, 143, ring * 0.18);
        g = _lerp(g, 220, ring * 0.18);
        b = _lerp(b, 196, ring * 0.18);
      }

      image.setPixelRgba(
        x,
        y,
        r.round().clamp(0, 255),
        g.round().clamp(0, 255),
        b.round().clamp(0, 255),
        255,
      );
    }
  }
  return image;
}

img.Image _buildForeground(int seed) {
  final image = img.Image(width: _hiSize, height: _hiSize, numChannels: 4);
  img.fill(image, color: _rgba(0, 0, 0, 0));

  final sparkShiftX = ((((seed >> 10) & 0xF) - 8) * 1.4).toDouble();
  final sparkShiftY = (((seed >> 14) & 0xF) - 8).toDouble();

  _drawSoftEllipse(
    image,
    centerX: _s(512),
    centerY: _s(716),
    radiusX: _s(314),
    radiusY: _s(33),
    alpha: 0.25,
  );

  const coverColor = [208, 142, 63];
  const spineColor = [228, 164, 78];
  const leftPage = [255, 243, 222];
  const rightPage = [246, 231, 206];
  const creaseColor = [221, 196, 156];
  const creaseLine = [198, 171, 127];
  const inkColor = [27, 87, 76];
  const bookmarkColor = [244, 177, 82];
  const bookmarkHighlight = [255, 213, 142];
  const sparkColor = [168, 230, 207];

  _fillRoundedPolygon(
    image,
    const [
      math.Point<double>(512, 438),
      math.Point<double>(246, 388),
      math.Point<double>(212, 680),
      math.Point<double>(512, 742),
    ],
    26,
    _rgba(coverColor[0], coverColor[1], coverColor[2]),
  );
  _fillRoundedPolygon(
    image,
    const [
      math.Point<double>(512, 438),
      math.Point<double>(778, 388),
      math.Point<double>(812, 680),
      math.Point<double>(512, 742),
    ],
    26,
    _rgba(coverColor[0], coverColor[1], coverColor[2]),
  );
  img.fillRect(
    image,
    x1: _s(490),
    y1: _s(432),
    x2: _s(534),
    y2: _s(744),
    radius: _s(18),
    color: _rgba(spineColor[0], spineColor[1], spineColor[2]),
  );

  _fillRoundedPolygon(
    image,
    const [
      math.Point<double>(512, 430),
      math.Point<double>(266, 390),
      math.Point<double>(238, 654),
      math.Point<double>(512, 700),
    ],
    20,
    _rgba(leftPage[0], leftPage[1], leftPage[2]),
  );
  _fillRoundedPolygon(
    image,
    const [
      math.Point<double>(512, 430),
      math.Point<double>(758, 390),
      math.Point<double>(786, 654),
      math.Point<double>(512, 700),
    ],
    20,
    _rgba(rightPage[0], rightPage[1], rightPage[2]),
  );

  img.fillRect(
    image,
    x1: _s(502),
    y1: _s(428),
    x2: _s(522),
    y2: _s(704),
    radius: _s(10),
    color: _rgba(creaseColor[0], creaseColor[1], creaseColor[2]),
  );
  img.fillRect(
    image,
    x1: _s(510),
    y1: _s(432),
    x2: _s(514),
    y2: _s(701),
    radius: _s(2),
    color: _rgba(creaseLine[0], creaseLine[1], creaseLine[2]),
  );

  final ink = _rgba(inkColor[0], inkColor[1], inkColor[2]);
  _strokeLine(image, 306, 478, 456, 506, 15, ink);
  _strokeLine(image, 296, 528, 456, 558, 15, ink);
  _strokeLine(image, 286, 578, 404, 598, 15, ink);
  _strokeLine(image, 718, 478, 568, 506, 15, ink);
  _strokeLine(image, 728, 528, 568, 558, 15, ink);
  _strokeLine(image, 738, 578, 620, 598, 15, ink);

  _fillPolygon(
    image,
    const [
      math.Point<double>(540, 423),
      math.Point<double>(596, 414),
      math.Point<double>(600, 600),
      math.Point<double>(570, 566),
      math.Point<double>(542, 606),
    ],
    _rgba(bookmarkColor[0], bookmarkColor[1], bookmarkColor[2]),
  );
  _strokeLine(
    image,
    551,
    434,
    553,
    586,
    5,
    _rgba(bookmarkHighlight[0], bookmarkHighlight[1], bookmarkHighlight[2], 210),
  );

  final sparkCenter = math.Point<double>(
    704 + sparkShiftX,
    310 + sparkShiftY,
  );
  _fillStar(
    image,
    sparkCenter,
    35,
    9.5,
    _rgba(sparkColor[0], sparkColor[1], sparkColor[2]),
  );

  img.fillCircle(
    image,
    x: _s(278 - sparkShiftX * 0.5),
    y: _s(336 + sparkShiftY * 0.4),
    radius: _s(10.5),
    antialias: true,
    color: _rgba(bookmarkColor[0], bookmarkColor[1], bookmarkColor[2]),
  );

  return image;
}

List<img.Point> _roundedPolygon(
  List<math.Point<double>> vertices,
  double radius,
) {
  final result = <img.Point>[];
  const steps = 6;
  final count = vertices.length;
  for (var i = 0; i < count; i++) {
    final current = vertices[i];
    final previous = vertices[(i - 1 + count) % count];
    final next = vertices[(i + 1) % count];
    final toPrevious = previous - current;
    final toNext = next - current;
    final previousLength = toPrevious.magnitude;
    final nextLength = toNext.magnitude;
    final cornerRadius = math.min(
      radius,
      math.min(previousLength, nextLength) * 0.45,
    );
    final start =
        current + toPrevious * (cornerRadius / previousLength);
    final end = current + toNext * (cornerRadius / nextLength);
    for (var step = 0; step <= steps; step++) {
      final t = step / steps;
      final inverse = 1 - t;
      final point =
          start * (inverse * inverse) +
          current * (2 * inverse * t) +
          end * (t * t);
      result.add(img.Point(_s(point.x), _s(point.y)));
    }
  }
  return result;
}

void _fillRoundedPolygon(
  img.Image image,
  List<math.Point<double>> vertices,
  double radius,
  img.Color color,
) {
  img.fillPolygon(
    image,
    vertices: _roundedPolygon(vertices, radius),
    color: color,
  );
}

void _fillPolygon(
  img.Image image,
  List<math.Point<double>> vertices,
  img.Color color,
) {
  img.fillPolygon(
    image,
    vertices: [for (final point in vertices) img.Point(_s(point.x), _s(point.y))],
    color: color,
  );
}

void _strokeLine(
  img.Image image,
  double x1,
  double y1,
  double x2,
  double y2,
  double thickness,
  img.Color color,
) {
  final scaledThickness = thickness * _scale;
  img.drawLine(
    image,
    x1: _s(x1),
    y1: _s(y1),
    x2: _s(x2),
    y2: _s(y2),
    thickness: scaledThickness,
    antialias: true,
    color: color,
  );
  final capRadius = (scaledThickness / 2).round();
  img.fillCircle(
    image,
    x: _s(x1),
    y: _s(y1),
    radius: capRadius,
    antialias: true,
    color: color,
  );
  img.fillCircle(
    image,
    x: _s(x2),
    y: _s(y2),
    radius: capRadius,
    antialias: true,
    color: color,
  );
}

void _fillStar(
  img.Image image,
  math.Point<double> center,
  double outerRadius,
  double innerRadius,
  img.Color color,
) {
  final points = <img.Point>[];
  const total = 8;
  for (var i = 0; i < total; i++) {
    final angle = -math.pi / 2 + i * (math.pi * 2 / total);
    final radius = i.isEven ? outerRadius : innerRadius;
    points.add(
      img.Point(
        _s(center.x + math.cos(angle) * radius),
        _s(center.y + math.sin(angle) * radius),
      ),
    );
  }
  img.fillPolygon(image, vertices: points, color: color);
}

void _drawSoftEllipse(
  img.Image image, {
  required int centerX,
  required int centerY,
  required int radiusX,
  required int radiusY,
  required double alpha,
}) {
  final left = math.max(0, centerX - radiusX);
  final right = math.min(image.width - 1, centerX + radiusX);
  final top = math.max(0, centerY - radiusY);
  final bottom = math.min(image.height - 1, centerY + radiusY);
  for (var y = top; y <= bottom; y++) {
    final ny = (y - centerY) / radiusY;
    for (var x = left; x <= right; x++) {
      final nx = (x - centerX) / radiusX;
      final squared = nx * nx + ny * ny;
      if (squared >= 1) {
        continue;
      }
      final fade = 1 - squared;
      final sourceAlpha = alpha * fade * fade;
      if (sourceAlpha <= 0) {
        continue;
      }
      final pixel = image.getPixel(x, y);
      final destinationAlpha = pixel.a / 255.0;
      final outAlpha = sourceAlpha + destinationAlpha * (1 - sourceAlpha);
      if (outAlpha <= 0) {
        continue;
      }
      final factor = destinationAlpha * (1 - sourceAlpha) / outAlpha;
      image.setPixelRgba(
        x,
        y,
        (pixel.r * factor).round().clamp(0, 255),
        (pixel.g * factor).round().clamp(0, 255),
        (pixel.b * factor).round().clamp(0, 255),
        (outAlpha * 255).round().clamp(0, 255),
      );
    }
  }
}
