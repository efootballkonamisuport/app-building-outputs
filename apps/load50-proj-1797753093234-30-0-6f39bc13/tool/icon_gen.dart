import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const double _center = _size / 2;

const int _bgTop = 0x0D4635;
const int _bgBottom = 0x1F7D5D;
const int _mint = 0x63DFAD;
const int _cream = 0xFFF6DF;
const int _gold = 0xFFC857;
const int _discHighlight = 0x145540;
const int _discShade = 0x092F25;

void main(List<String> args) {
  final appName = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Load 30-0';
  final style =
      args.length > 1 && args[1].trim().isNotEmpty ? args[1].trim() : 'Modern';

  final outputDir = Directory('assets/icon')..createSync(recursive: true);

  final icon = _renderIcon();
  final iconFile = File('${outputDir.path}/app_icon.png');
  iconFile.writeAsBytesSync(img.encodePng(icon, level: 9));

  final foreground = _renderForeground();
  final foregroundFile = File('${outputDir.path}/app_icon_foreground.png');
  foregroundFile.writeAsBytesSync(img.encodePng(foreground, level: 9));

  stdout.writeln(
    'Generated launcher icons for "$appName" ($style):',
  );
  stdout.writeln('  ${iconFile.path} (${icon.width}x${icon.height}, opaque)');
  stdout.writeln(
    '  ${foregroundFile.path} '
    '(${foreground.width}x${foreground.height}, transparent)',
  );
}

img.Image _renderIcon() {
  final image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );

  // Diagonal emerald gradient backdrop.
  for (var y = 0; y < _size; y++) {
    for (var x = 0; x < _size; x++) {
      final t = (x + y) / (2 * (_size - 1));
      final color = _mixHex(_bgTop, _bgBottom, _ease(t));
      _blendPixel(image, x, y, color, 1);
    }
  }

  // Large, quiet tonal shapes for depth and energy.
  _paintSoftDisc(image, 892, 88, 430, _mint, 0.2, feather: 260);
  _paintSoftDisc(image, 64, 970, 400, 0x062D22, 0.42, feather: 210);
  _paintSoftDisc(image, 150, 120, 190, 0x3CB894, 0.12, feather: 150);

  // Small sparkle accents in the upper-right corner.
  _paintDisc(image, 850, 168, 21, _gold, 0.96);
  _paintDisc(image, 894, 221, 7, _cream, 0.72);
  _paintDisc(image, 814, 219, 4.5, _mint, 0.7);

  _paintEmblem(
    image,
    withShadow: true,
  );

  return image;
}

img.Image _renderForeground() {
  final image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );

  // The emblem has a 648px footprint, comfortably inside the 675px
  // adaptive-icon safe zone (central 66% of the canvas).
  _paintEmblem(
    image,
    withShadow: false,
  );

  return image;
}

void _paintEmblem(img.Image image, {required bool withShadow}) {
  const discRadius = 322.0;

  if (withShadow) {
    _paintSoftDisc(
      image,
      _center,
      _center + 18,
      discRadius + 16,
      0x031A14,
      0.35,
      feather: 42,
    );
  }

  // Dark outer rim, then a softly lit emerald plate.
  _paintDisc(image, _center, _center, discRadius + 3, 0x072B21, 0.95);
  _paintRadialDisc(
    image,
    _center,
    _center,
    discRadius,
    _discHighlight,
    _discShade,
  );

  // A quiet inner halo lifts the plate away from the rim.
  _paintSoftDisc(
    image,
    438,
    430,
    235,
    _mint,
    0.075,
    feather: 190,
    clipRadius: discRadius - 5,
  );
  _paintRing(image, _center, _center, 300, 3.2, _cream, 0.11);

  // Thirty day-beads: the first 24 form the completed arc.
  const beadCount = 30;
  const completed = 24;
  const beadRadius = 15.0;
  const beadRingRadius = 256.0;

  for (var i = 0; i < beadCount; i++) {
    final angle = -math.pi / 2 + i * 2 * math.pi / beadCount;
    final x = _center + beadRingRadius * math.cos(angle);
    final y = _center + beadRingRadius * math.sin(angle);
    _paintDisc(
      image,
      x,
      y,
      beadRadius,
      _cream,
      i < completed ? 0.98 : 0.2,
    );
  }

  // Bold gold check mark, built from two round-capped capsules.
  const a = _Point(414, 524);
  const b = _Point(483, 593);
  const c = _Point(620, 440);
  const strokeRadius = 36.5;

  _paintCapsule(image, a, b, strokeRadius, _gold, 1);
  _paintCapsule(image, b, c, strokeRadius, _gold, 1);
  _paintDisc(image, b.x, b.y, strokeRadius, _gold, 1);
}

void _paintCapsule(
  img.Image image,
  _Point a,
  _Point b,
  double radius,
  int color,
  double alpha,
) {
  final minX = (math.min(a.x, b.x) - radius - 1).floor();
  final maxX = (math.max(a.x, b.x) + radius + 1).ceil();
  final minY = (math.min(a.y, b.y) - radius - 1).floor();
  final maxY = (math.max(a.y, b.y) + radius + 1).ceil();

  final dx = b.x - a.x;
  final dy = b.y - a.y;
  final lengthSquared = dx * dx + dy * dy;

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final px = x + 0.5;
      final py = y + 0.5;
      final t = lengthSquared == 0
          ? 0.0
          : (((px - a.x) * dx + (py - a.y) * dy) / lengthSquared).clamp(
              0.0,
              1.0,
            );
      final nearestX = a.x + t * dx;
      final nearestY = a.y + t * dy;
      final distance = math.sqrt(
        (px - nearestX) * (px - nearestX) + (py - nearestY) * (py - nearestY),
      );
      final coverage = (radius + 0.5 - distance).clamp(0.0, 1.0) * alpha;
      if (coverage > 0) {
        _blendPixel(image, x, y, color, coverage);
      }
    }
  }
}

void _paintDisc(
  img.Image image,
  double cx,
  double cy,
  double radius,
  int color,
  double alpha,
) {
  if (alpha <= 0 || radius <= 0) return;
  final minX = (cx - radius - 1).floor();
  final maxX = (cx + radius + 1).ceil();
  final minY = (cy - radius - 1).floor();
  final maxY = (cy + radius + 1).ceil();

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final dx = x + 0.5 - cx;
      final dy = y + 0.5 - cy;
      final distance = math.sqrt(dx * dx + dy * dy);
      final coverage = (radius + 0.5 - distance).clamp(0.0, 1.0) * alpha;
      if (coverage > 0) {
        _blendPixel(image, x, y, color, coverage);
      }
    }
  }
}

void _paintSoftDisc(
  img.Image image,
  double cx,
  double cy,
  double radius,
  int color,
  double alpha, {
  required double feather,
  double? clipRadius,
}) {
  final minX = (cx - radius - 1).floor();
  final maxX = (cx + radius + 1).ceil();
  final minY = (cy - radius - 1).floor();
  final maxY = (cy + radius + 1).ceil();
  final solidRadius = math.max(0.0, radius - feather);

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      if (clipRadius != null) {
        final clipX = x + 0.5 - _center;
        final clipY = y + 0.5 - _center;
        if (clipX * clipX + clipY * clipY > clipRadius * clipRadius) {
          continue;
        }
      }
      final dx = x + 0.5 - cx;
      final dy = y + 0.5 - cy;
      final distance = math.sqrt(dx * dx + dy * dy);
      if (distance > radius) continue;
      final t = ((distance - solidRadius) / feather).clamp(0.0, 1.0);
      final falloff = 1 - t * t * (3 - 2 * t);
      final coverage = alpha * falloff;
      if (coverage > 0) {
        _blendPixel(image, x, y, color, coverage);
      }
    }
  }
}

void _paintRing(
  img.Image image,
  double cx,
  double cy,
  double radius,
  double thickness,
  int color,
  double alpha,
) {
  final outer = radius + thickness / 2;
  final inner = radius - thickness / 2;
  final minX = (cx - outer - 1).floor();
  final maxX = (cx + outer + 1).ceil();
  final minY = (cy - outer - 1).floor();
  final maxY = (cy + outer + 1).ceil();

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final dx = x + 0.5 - cx;
      final dy = y + 0.5 - cy;
      final distance = math.sqrt(dx * dx + dy * dy);
      final outerCoverage = (outer + 0.5 - distance).clamp(0.0, 1.0);
      final innerCoverage = (distance - inner + 0.5).clamp(0.0, 1.0);
      final coverage = outerCoverage * innerCoverage * alpha;
      if (coverage > 0) {
        _blendPixel(image, x, y, color, coverage);
      }
    }
  }
}

void _paintRadialDisc(
  img.Image image,
  double cx,
  double cy,
  double radius,
  int innerColor,
  int outerColor,
) {
  final lightX = cx - 52;
  final lightY = cy - 62;
  final lightRadius = radius * 1.22;
  final minX = (cx - radius - 1).floor();
  final maxX = (cx + radius + 1).ceil();
  final minY = (cy - radius - 1).floor();
  final maxY = (cy + radius + 1).ceil();

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final dx = x + 0.5 - cx;
      final dy = y + 0.5 - cy;
      final distance = math.sqrt(dx * dx + dy * dy);
      final coverage = (radius + 0.5 - distance).clamp(0.0, 1.0);
      if (coverage <= 0) continue;

      final lx = x + 0.5 - lightX;
      final ly = y + 0.5 - lightY;
      final lightDistance = math.sqrt(lx * lx + ly * ly);
      final t = _ease((lightDistance / lightRadius).clamp(0.0, 1.0));
      final color = _mixHex(innerColor, outerColor, t);
      _blendPixel(image, x, y, color, coverage);
    }
  }
}

void _blendPixel(
  img.Image image,
  int x,
  int y,
  int color,
  double coverage,
) {
  if (x < 0 || y < 0 || x >= image.width || y >= image.height) return;
  final sourceAlpha = coverage.clamp(0.0, 1.0);
  if (sourceAlpha <= 0) return;

  final pixel = image.getPixel(x, y);
  final destinationAlpha = pixel.a / 255;
  final outAlpha = sourceAlpha + destinationAlpha * (1 - sourceAlpha);
  if (outAlpha <= 0) return;

  final inverseSource = destinationAlpha * (1 - sourceAlpha);
  final r = (((color >> 16) & 0xFF) * sourceAlpha + pixel.r * inverseSource) /
      outAlpha;
  final g = (((color >> 8) & 0xFF) * sourceAlpha + pixel.g * inverseSource) /
      outAlpha;
  final b = ((color & 0xFF) * sourceAlpha + pixel.b * inverseSource) / outAlpha;

  pixel.setRgba(r, g, b, outAlpha * 255);
}

int _mixHex(int from, int to, double t) {
  final r = _mixChannel((from >> 16) & 0xFF, (to >> 16) & 0xFF, t);
  final g = _mixChannel((from >> 8) & 0xFF, (to >> 8) & 0xFF, t);
  final b = _mixChannel(from & 0xFF, to & 0xFF, t);
  return (r << 16) | (g << 8) | b;
}

int _mixChannel(int from, int to, double t) {
  return (from + (to - from) * t).round().clamp(0, 255);
}

double _ease(double t) => t * t * (3 - 2 * t);

class _Point {
  const _Point(this.x, this.y);

  final double x;
  final double y;
}
