import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load 8-0';
  final String style = args.length > 1 ? args[1] : 'modern';
  final _Palette palette = _paletteFor('$name|$style');

  final img.Image background = _renderBackground(palette);
  final img.Image foreground = _renderForeground(palette);
  final img.Image icon = _composite(background, foreground);

  final Directory dir = Directory('assets/icon')..createSync(recursive: true);
  File('${dir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon), flush: true);
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground), flush: true);

  stdout.writeln('Generated launcher icons for $name ($style).');
}

class _Palette {
  const _Palette({
    required this.top,
    required this.bottom,
    required this.glow,
    required this.deep,
    required this.accent,
    required this.symbol,
    required this.angle,
  });

  final _Rgb top;
  final _Rgb bottom;
  final _Rgb glow;
  final _Rgb deep;
  final _Rgb accent;
  final _Rgb symbol;
  final double angle;
}

class _Rgb {
  const _Rgb(this.r, this.g, this.b);
  final double r;
  final double g;
  final double b;

  _Rgb mix(_Rgb other, double t) {
    final double u = t.clamp(0.0, 1.0);
    return _Rgb(
      r + (other.r - r) * u,
      g + (other.g - g) * u,
      b + (other.b - b) * u,
    );
  }
}

int _stableHash(String value) {
  int hash = 0x811C9DC5;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

_Palette _paletteFor(String seed) {
  const List<_Rgb> accents = <_Rgb>[
    _Rgb(255, 179, 92),
    _Rgb(255, 138, 101),
    _Rgb(255, 200, 87),
    _Rgb(255, 158, 128),
  ];
  final int hash = _stableHash(seed);
  final _Rgb accent = accents[hash % accents.length];
  final double angle = (hash % 4) * (math.pi / 2);

  return _Palette(
    top: const _Rgb(24, 78, 70),
    bottom: const _Rgb(44, 122, 108),
    glow: const _Rgb(130, 212, 192),
    deep: const _Rgb(12, 52, 46),
    accent: accent,
    symbol: const _Rgb(248, 255, 252),
    angle: angle,
  );
}

double _clamp01(double value) => value.clamp(0.0, 1.0);

double _smoothEdge(double sdf) => _clamp01(0.5 - sdf);

double _segmentDistance(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
) {
  final double abx = bx - ax;
  final double aby = by - ay;
  final double apx = px - ax;
  final double apy = py - ay;
  final double lengthSquared = abx * abx + aby * aby;
  double t = lengthSquared == 0 ? 0 : (apx * abx + apy * aby) / lengthSquared;
  t = t.clamp(0.0, 1.0);
  final double dx = apx - abx * t;
  final double dy = apy - aby * t;
  return math.sqrt(dx * dx + dy * dy);
}

class _Blend {
  double r = 0;
  double g = 0;
  double b = 0;
  double a = 0;

  void over(_Rgb color, double coverage) {
    final double c = _clamp01(coverage);
    if (c <= 0) return;
    final double keep = 1 - c;
    r = color.r * c + r * keep;
    g = color.g * c + g * keep;
    b = color.b * c + b * keep;
    a = c + a * keep;
  }
}

img.Image _composite(img.Image background, img.Image foreground) {
  final img.Image image =
      img.Image(width: _size, height: _size, numChannels: 4);
  for (int y = 0; y < _size; y += 1) {
    for (int x = 0; x < _size; x += 1) {
      final img.Pixel back = background.getPixel(x, y);
      final img.Pixel front = foreground.getPixel(x, y);
      final double alpha = front.a / 255.0;
      final double inverse = 1 - alpha;
      image.setPixelRgba(
        x,
        y,
        (front.r * alpha + back.r * inverse).round().clamp(0, 255),
        (front.g * alpha + back.g * inverse).round().clamp(0, 255),
        (front.b * alpha + back.b * inverse).round().clamp(0, 255),
        255,
      );
    }
  }
  return image;
}

img.Image _renderBackground(_Palette palette) {
  final img.Image image =
      img.Image(width: _size, height: _size, numChannels: 4);
  const double cx = _size / 2;
  const double cy = _size / 2;
  final double dxAxis = math.cos(palette.angle);
  final double dyAxis = math.sin(palette.angle);

  for (int y = 0; y < _size; y += 1) {
    final double py = y + 0.5;
    for (int x = 0; x < _size; x += 1) {
      final double px = x + 0.5;

      final double nx = (px - cx) / _size;
      final double ny = (py - cy) / _size;
      final double along = _clamp01(0.5 + (nx * dxAxis + ny * dyAxis) * 0.9);
      _Rgb color = palette.top.mix(palette.bottom, along);

      final double glowDx = (px - _size * 0.76) / _size;
      final double glowDy = (py - _size * 0.2) / _size;
      final double glowDistance = math.sqrt(glowDx * glowDx + glowDy * glowDy);
      final double glow =
          math.exp(-(glowDistance * glowDistance) / 0.09) * 0.42;
      color = color.mix(palette.glow, glow);

      final double deepDx = (px - _size * 0.14) / _size;
      final double deepDy = (py - _size * 0.9) / _size;
      final double deepDistance = math.sqrt(deepDx * deepDx + deepDy * deepDy);
      final double deep =
          math.exp(-(deepDistance * deepDistance) / 0.14) * 0.55;
      color = color.mix(palette.deep, deep);

      final double ringDistance =
          math.sqrt((px - cx) * (px - cx) + (py - cy) * (py - cy));
      final double halo = math.exp(
        -math.pow((ringDistance - _size * 0.36) / (_size * 0.11), 2).toDouble(),
      );
      color = color.mix(palette.glow, halo * 0.08);

      image.setPixelRgba(
        x,
        y,
        color.r.round().clamp(0, 255),
        color.g.round().clamp(0, 255),
        color.b.round().clamp(0, 255),
        255,
      );
    }
  }
  return image;
}

img.Image _renderForeground(_Palette palette) {
  final img.Image image =
      img.Image(width: _size, height: _size, numChannels: 4);
  const double cx = _size / 2;
  const double cy = _size / 2;
  const double ringRadius = 258;
  const double ringThickness = 58;
  const double ringHalf = ringThickness / 2;

  const double arcStart = -108;
  const double arcEnd = -18;
  final double arcStartRad = arcStart * math.pi / 180;
  final double arcEndRad = arcEnd * math.pi / 180;
  final double capStartX = cx + ringRadius * math.cos(arcStartRad);
  final double capStartY = cy + ringRadius * math.sin(arcStartRad);
  final double capEndX = cx + ringRadius * math.cos(arcEndRad);
  final double capEndY = cy + ringRadius * math.sin(arcEndRad);

  const double checkHalf = 35;
  const double ax = 398;
  const double ay = 515;
  const double mx = 480;
  const double my = 598;
  const double bx = 634;
  const double by = 425;

  const double arcWidth = arcEnd - arcStart;

  for (int y = 0; y < _size; y += 1) {
    final double py = y + 0.5;
    for (int x = 0; x < _size; x += 1) {
      final double px = x + 0.5;
      final double dx = px - cx;
      final double dy = py - cy;
      final double distance = math.sqrt(dx * dx + dy * dy);

      final double ringCov =
          _smoothEdge((distance - ringRadius).abs() - ringHalf);

      double arcCov = 0;
      if (ringCov > 0) {
        final double degrees = math.atan2(dy, dx) * 180 / math.pi;
        double delta = (degrees - arcStart) % 360;
        if (delta < 0) delta += 360;
        if (delta <= arcWidth) {
          final double edgePx =
              math.min(delta, arcWidth - delta) * math.pi / 180 * ringRadius;
          arcCov = ringCov * _clamp01(edgePx + 0.5);
        }
      }
      final double capStart = _smoothEdge(math.sqrt(
              (px - capStartX) * (px - capStartX) +
                  (py - capStartY) * (py - capStartY)) -
          ringHalf);
      final double capEnd = _smoothEdge(math.sqrt(
              (px - capEndX) * (px - capEndX) +
                  (py - capEndY) * (py - capEndY)) -
          ringHalf);
      arcCov = math.max(arcCov, math.max(capStart, capEnd));

      final double checkFirst =
          _smoothEdge(_segmentDistance(px, py, ax, ay, mx, my) - checkHalf);
      final double checkSecond =
          _smoothEdge(_segmentDistance(px, py, mx, my, bx, by) - checkHalf);
      final double checkJoint = _smoothEdge(
        math.sqrt((px - mx) * (px - mx) + (py - my) * (py - my)) - checkHalf,
      );
      final double checkCov =
          math.max(math.max(checkFirst, checkSecond), checkJoint);

      final double alphaTest = math.max(ringCov, math.max(arcCov, checkCov));
      if (alphaTest <= 0.001) {
        image.setPixelRgba(x, y, 0, 0, 0, 0);
        continue;
      }

      final _Blend blend = _Blend();
      blend.over(palette.symbol, ringCov);
      blend.over(palette.accent, arcCov);
      blend.over(palette.symbol, checkCov);

      final double alpha = _clamp01(blend.a);
      final int outR = alpha == 0 ? 0 : (blend.r / alpha).round().clamp(0, 255);
      final int outG = alpha == 0 ? 0 : (blend.g / alpha).round().clamp(0, 255);
      final int outB = alpha == 0 ? 0 : (blend.b / alpha).round().clamp(0, 255);
      image.setPixelRgba(x, y, outR, outG, outB, (alpha * 255).round());
    }
  }
  return image;
}
