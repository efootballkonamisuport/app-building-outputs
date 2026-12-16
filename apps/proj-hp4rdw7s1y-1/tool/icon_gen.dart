import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Fireworks Fun';
  final style = args.length > 1 ? args[1] : 'Modern (Material 3)';
  final palette = _paletteFor(name, style);
  final seed = _hash('$name|$style');

  final full = _Canvas(_size, _size);
  _paintBackground(full, palette, seed);
  _paintBurst(
    full,
    palette,
    center: const _Vec2(512, 508),
    rayScale: 1.0,
  );
  _save(full, 'assets/icon/app_icon.png');

  final foreground = _Canvas(_size, _size);
  _paintBurst(
    foreground,
    palette,
    center: const _Vec2(512, 512),
    rayScale: 0.9,
    glowScale: 0.5,
  );
  _save(foreground, 'assets/icon/app_icon_foreground.png');

  stdout.writeln('Generated fireworks launcher icons for "$name" ($style).');
}

int _hash(String value) {
  var h = 17;
  for (final unit in value.codeUnits) {
    h = (h * 31 + unit) & 0x7fffffff;
  }
  return h;
}

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.glow,
    required this.rayA,
    required this.rayB,
    required this.rayC,
    required this.spark,
  });

  final _Rgb bgTop;
  final _Rgb bgBottom;
  final _Rgb glow;
  final _Rgb rayA;
  final _Rgb rayB;
  final _Rgb rayC;
  final _Rgb spark;
}

final List<_Palette> _palettes = [
  _Palette(
    bgTop: _Rgb.hex(0x0F0A2C),
    bgBottom: _Rgb.hex(0x2A1668),
    glow: _Rgb.hex(0x6C4BE0),
    rayA: _Rgb.hex(0xFFC24D),
    rayB: _Rgb.hex(0xFF7AB8),
    rayC: _Rgb.hex(0x6FE3FF),
    spark: _Rgb.hex(0xFFF6DC),
  ),
  _Palette(
    bgTop: _Rgb.hex(0x07182B),
    bgBottom: _Rgb.hex(0x123A5C),
    glow: _Rgb.hex(0x1E88E5),
    rayA: _Rgb.hex(0xFFD166),
    rayB: _Rgb.hex(0xFF8A65),
    rayC: _Rgb.hex(0x8CF2B0),
    spark: _Rgb.hex(0xFFF8E1),
  ),
  _Palette(
    bgTop: _Rgb.hex(0x1B0A24),
    bgBottom: _Rgb.hex(0x3B1552),
    glow: _Rgb.hex(0xA84BDE),
    rayA: _Rgb.hex(0xFFB74D),
    rayB: _Rgb.hex(0xFF6BB0),
    rayC: _Rgb.hex(0x9BE8FF),
    spark: _Rgb.hex(0xFFF3E0),
  ),
];

_Palette _paletteFor(String name, String style) {
  final lower = style.toLowerCase();
  if (lower.contains('material') || lower.contains('modern') || lower.contains('m3')) {
    return _palettes[0];
  }
  return _palettes[_hash('$name|$style') % _palettes.length];
}

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  factory _Rgb.hex(int hex) => _Rgb(
        ((hex >> 16) & 0xFF) / 255.0,
        ((hex >> 8) & 0xFF) / 255.0,
        (hex & 0xFF) / 255.0,
      );

  final double r;
  final double g;
  final double b;

  _Rgb mix(_Rgb other, double t) {
    final k = t.clamp(0.0, 1.0);
    return _Rgb(r + (other.r - r) * k, g + (other.g - g) * k, b + (other.b - b) * k);
  }

  _Rgb lighten(double t) => mix(const _Rgb(1, 1, 1), t);
}

class _Vec2 {
  const _Vec2(this.x, this.y);

  final double x;
  final double y;

  _Vec2 operator +(_Vec2 other) => _Vec2(x + other.x, y + other.y);
  _Vec2 operator -(_Vec2 other) => _Vec2(x - other.x, y - other.y);
  _Vec2 operator *(double k) => _Vec2(x * k, y * k);
  double get length => math.sqrt(x * x + y * y);
}

class _Canvas {
  _Canvas(this.width, this.height) : _data = Float32List(width * height * 4);

  final int width;
  final int height;
  final Float32List _data;

  void set(int x, int y, _Rgb color, double alpha) {
    if (x < 0 || y < 0 || x >= width || y >= height) return;
    final i = (y * width + x) * 4;
    _data[i] = color.r;
    _data[i + 1] = color.g;
    _data[i + 2] = color.b;
    _data[i + 3] = alpha.clamp(0.0, 1.0);
  }

  void blend(int x, int y, _Rgb color, double alpha) {
    if (x < 0 || y < 0 || x >= width || y >= height) return;
    final a = alpha.clamp(0.0, 1.0);
    if (a <= 0) return;
    final i = (y * width + x) * 4;
    final da = _data[i + 3];
    final outA = a + da * (1 - a);
    if (outA <= 0) return;
    final inv = da * (1 - a);
    _data[i] = (color.r * a + _data[i] * inv) / outA;
    _data[i + 1] = (color.g * a + _data[i + 1] * inv) / outA;
    _data[i + 2] = (color.b * a + _data[i + 2] * inv) / outA;
    _data[i + 3] = outA;
  }

  img.Image toImage() {
    final image = img.Image(width: width, height: height, numChannels: 4);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final i = (y * width + x) * 4;
        image.setPixelRgba(
          x,
          y,
          (_data[i] * 255).round().clamp(0, 255),
          (_data[i + 1] * 255).round().clamp(0, 255),
          (_data[i + 2] * 255).round().clamp(0, 255),
          (_data[i + 3] * 255).round().clamp(0, 255),
        );
      }
    }
    return image;
  }
}

void _save(_Canvas canvas, String path) {
  final file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(img.encodePng(canvas.toImage()), flush: true);
}

void _paintBackground(_Canvas canvas, _Palette p, int seed) {
  const cx = 512.0;
  const cy = 528.0;

  for (var y = 0; y < _size; y++) {
    final v = y / (_size - 1);
    final smooth = v * v * (3 - 2 * v);
    final base = p.bgTop.mix(p.bgBottom, smooth);
    for (var x = 0; x < _size; x++) {
      final dx = x + 0.5 - cx;
      final dy = y + 0.5 - cy;
      final d = math.sqrt(dx * dx + dy * dy) / 760.0;
      final g = d >= 1 ? 0.0 : math.pow(1 - d, 1.7).toDouble();
      var color = base.mix(p.glow, g * 0.42);

      final cdx = x + 0.5 - 140;
      final cdy = y + 0.5 - 120;
      final dc = math.sqrt(cdx * cdx + cdy * cdy) / 620.0;
      if (dc < 1) {
        final t = math.pow(1 - dc, 2).toDouble();
        color = color.mix(p.rayC, 0.12 * t);
      }

      final wdx = x + 0.5 - 900;
      final wdy = y + 0.5 - 900;
      final dw = math.sqrt(wdx * wdx + wdy * wdy) / 560.0;
      if (dw < 1) {
        final t = math.pow(1 - dw, 2).toDouble();
        color = color.mix(p.rayB, 0.11 * t);
      }

      canvas.set(x, y, color, 1.0);
    }
  }

  final random = math.Random(seed);
  for (var i = 0; i < 96; i++) {
    final sx = 64 + random.nextDouble() * (_size - 128);
    final sy = 64 + random.nextDouble() * (_size - 128);
    final dc = math.sqrt((sx - 512) * (sx - 512) + (sy - 512) * (sy - 512));
    if (dc < 320 && random.nextDouble() < 0.72) continue;
    final radius = 1.4 + random.nextDouble() * 2.6;
    final alpha = 0.16 + random.nextDouble() * 0.46;
    _glow(canvas, sx, sy, radius * 2.4, p.spark, alpha * 0.55);
    _disc(canvas, sx, sy, radius, p.spark, alpha);
  }

  for (var i = 0; i < 7; i++) {
    final bx = 90 + random.nextDouble() * (_size - 180);
    final by = 90 + random.nextDouble() * (_size - 180);
    final br = 34 + random.nextDouble() * 48;
    _glow(canvas, bx, by, br, i.isEven ? p.glow : p.rayC, 0.08);
  }
}

void _paintBurst(
  _Canvas canvas,
  _Palette p, {
  required _Vec2 center,
  required double rayScale,
  double glowScale = 1.0,
}) {
  _glow(canvas, center.x, center.y, 260 * rayScale, p.rayA, 0.2 * glowScale);
  _glow(canvas, center.x, center.y, 150 * rayScale, p.spark, 0.24 * glowScale);

  // Short cyan rays sit between the main rays for a richer firework shell.
  for (var i = 0; i < 8; i++) {
    final angle = -math.pi / 2 + (i + 0.5) * math.pi / 4;
    final dir = _Vec2(math.cos(angle), math.sin(angle));
    final a = center + dir * (58 * rayScale);
    final b = center + dir * (162 * rayScale);
    _capsule(canvas, a, b, 17 * rayScale, 4.5 * rayScale, p.rayC, 0.92);
    _disc(canvas, b.x, b.y, 9 * rayScale, p.rayC.lighten(0.4), 0.95);
  }

  // Eight main rays alternate amber and pink with uneven lengths.
  for (var i = 0; i < 8; i++) {
    final angle = -math.pi / 2 + i * math.pi / 4;
    final dir = _Vec2(math.cos(angle), math.sin(angle));
    final isLong = i.isEven;
    final length = (isLong ? 282.0 : 232.0) * rayScale;
    final color = isLong ? p.rayA : p.rayB;
    final a = center + dir * (40 * rayScale);
    final b = center + dir * length;

    _capsule(canvas, a, b, 36 * rayScale, 14 * rayScale, color, 0.18);
    _capsule(canvas, a, b, 24 * rayScale, 6.5 * rayScale, color, 1.0);
    _capsule(
      canvas,
      center + dir * (52 * rayScale),
      center + dir * (length * 0.56),
      7 * rayScale,
      2.4 * rayScale,
      color.lighten(0.55),
      0.72,
    );

    _glow(canvas, b.x, b.y, 28 * rayScale, color, 0.55);
    _disc(canvas, b.x, b.y, 15 * rayScale, color.lighten(0.35), 1.0);
    _disc(canvas, b.x, b.y, 7 * rayScale, p.spark, 0.95);

    final normal = _Vec2(-dir.y, dir.x);
    final ember1 = center + dir * (length * 0.68) + normal * (14 * rayScale);
    final ember2 = center + dir * (length * 0.82) - normal * (12 * rayScale);
    _disc(canvas, ember1.x, ember1.y, 4.6 * rayScale, color.lighten(0.6), 0.85);
    _disc(canvas, ember2.x, ember2.y, 4.2 * rayScale, color.lighten(0.6), 0.8);
  }

  // Bright white-hot core.
  _glow(canvas, center.x, center.y, 70 * rayScale, p.rayA, 0.5);
  _disc(canvas, center.x, center.y, 46 * rayScale, p.spark, 1.0);
  _disc(canvas, center.x, center.y, 32 * rayScale, p.rayA.lighten(0.3), 1.0);
  _disc(canvas, center.x, center.y, 18 * rayScale, p.spark, 1.0);

  // Two four-point sparkles, echoing the Material "auto_awesome" shape.
  _sparkle(canvas, center + const _Vec2(-196, -168) * rayScale, 44 * rayScale, p.rayC.lighten(0.3), 0.96);
  _sparkle(canvas, center + const _Vec2(206, 190) * rayScale, 32 * rayScale, p.rayB.lighten(0.35), 0.96);
}

void _disc(_Canvas canvas, double cx, double cy, double radius, _Rgb color, double alpha) {
  final minX = (cx - radius - 2).floor();
  final maxX = (cx + radius + 2).ceil();
  final minY = (cy - radius - 2).floor();
  final maxY = (cy + radius + 2).ceil();
  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final dx = x + 0.5 - cx;
      final dy = y + 0.5 - cy;
      final dist = math.sqrt(dx * dx + dy * dy);
      final coverage = ((radius - dist) / 1.5 + 0.5).clamp(0.0, 1.0);
      if (coverage > 0) canvas.blend(x, y, color, alpha * coverage);
    }
  }
}

void _glow(_Canvas canvas, double cx, double cy, double radius, _Rgb color, double alpha) {
  final minX = (cx - radius).floor();
  final maxX = (cx + radius).ceil();
  final minY = (cy - radius).floor();
  final maxY = (cy + radius).ceil();
  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final dx = x + 0.5 - cx;
      final dy = y + 0.5 - cy;
      final dist = math.sqrt(dx * dx + dy * dy);
      if (dist >= radius) continue;
      final t = 1 - dist / radius;
      canvas.blend(x, y, color, alpha * t * t);
    }
  }
}

void _capsule(
  _Canvas canvas,
  _Vec2 a,
  _Vec2 b,
  double radiusA,
  double radiusB,
  _Rgb color,
  double alpha,
) {
  final maxRadius = math.max(radiusA, radiusB);
  final minX = (math.min(a.x, b.x) - maxRadius - 2).floor();
  final maxX = (math.max(a.x, b.x) + maxRadius + 2).ceil();
  final minY = (math.min(a.y, b.y) - maxRadius - 2).floor();
  final maxY = (math.max(a.y, b.y) + maxRadius + 2).ceil();

  final abx = b.x - a.x;
  final aby = b.y - a.y;
  final lengthSquared = abx * abx + aby * aby;

  for (var y = minY; y <= maxY; y++) {
    final py = y + 0.5;
    for (var x = minX; x <= maxX; x++) {
      final px = x + 0.5;
      double t = 0;
      if (lengthSquared > 0) {
        t = (((px - a.x) * abx + (py - a.y) * aby) / lengthSquared).clamp(0.0, 1.0);
      }
      final qx = a.x + abx * t;
      final qy = a.y + aby * t;
      final dx = px - qx;
      final dy = py - qy;
      final dist = math.sqrt(dx * dx + dy * dy);
      final radius = radiusA + (radiusB - radiusA) * t;
      final coverage = ((radius - dist) / 1.5 + 0.5).clamp(0.0, 1.0);
      if (coverage > 0) canvas.blend(x, y, color, alpha * coverage);
    }
  }
}

void _sparkle(_Canvas canvas, _Vec2 center, double radius, _Rgb color, double alpha) {
  final extent = (radius + 2).ceil();
  final minX = (center.x - extent).floor();
  final maxX = (center.x + extent).ceil();
  final minY = (center.y - extent).floor();
  final maxY = (center.y + extent).ceil();
  const power = 0.6;
  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final nx = (x + 0.5 - center.x) / radius;
      final ny = (y + 0.5 - center.y) / radius;
      final shape = math.pow(nx.abs(), power) + math.pow(ny.abs(), power);
      final d = math.pow(shape, 1 / power).toDouble();
      final coverage = ((1 - d) * radius / 1.6).clamp(0.0, 1.0);
      if (coverage > 0) canvas.blend(x, y, color, alpha * coverage);
    }
  }
}
