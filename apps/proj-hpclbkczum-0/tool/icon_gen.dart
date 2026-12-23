import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const double _aa = 1.2;

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  final double r;
  final double g;
  final double b;
}

class _Palette {
  const _Palette({
    required this.backgroundStart,
    required this.backgroundEnd,
    required this.glow,
    required this.ring,
    required this.creamStart,
    required this.creamEnd,
    required this.goldStart,
    required this.goldEnd,
    required this.medallionStart,
    required this.medallionEnd,
    required this.medallionGlow,
    required this.medallionRing,
  });

  final _Rgb backgroundStart;
  final _Rgb backgroundEnd;
  final _Rgb glow;
  final _Rgb ring;
  final _Rgb creamStart;
  final _Rgb creamEnd;
  final _Rgb goldStart;
  final _Rgb goldEnd;
  final _Rgb medallionStart;
  final _Rgb medallionEnd;
  final _Rgb medallionGlow;
  final _Rgb medallionRing;

  static const _modern = _Palette(
    backgroundStart: _Rgb(11, 47, 42),
    backgroundEnd: _Rgb(29, 98, 85),
    glow: _Rgb(63, 151, 133),
    ring: _Rgb(155, 231, 212),
    creamStart: _Rgb(255, 247, 232),
    creamEnd: _Rgb(255, 234, 201),
    goldStart: _Rgb(255, 198, 92),
    goldEnd: _Rgb(255, 180, 63),
    medallionStart: _Rgb(14, 58, 51),
    medallionEnd: _Rgb(31, 101, 88),
    medallionGlow: _Rgb(55, 139, 121),
    medallionRing: _Rgb(160, 242, 223),
  );

  static const _mint = _Palette(
    backgroundStart: _Rgb(9, 39, 47),
    backgroundEnd: _Rgb(21, 103, 99),
    glow: _Rgb(68, 165, 155),
    ring: _Rgb(173, 244, 233),
    creamStart: _Rgb(255, 250, 237),
    creamEnd: _Rgb(235, 246, 232),
    goldStart: _Rgb(172, 244, 224),
    goldEnd: _Rgb(114, 222, 199),
    medallionStart: _Rgb(12, 50, 56),
    medallionEnd: _Rgb(24, 107, 100),
    medallionGlow: _Rgb(62, 150, 141),
    medallionRing: _Rgb(179, 247, 236),
  );

  factory _Palette.forStyle(String style) {
    final normalized = style.trim().toLowerCase();
    if (normalized.contains('mint') ||
        normalized.contains('fresh') ||
        normalized.contains('cool')) {
      return _mint;
    }
    return _modern;
  }
}

void main(List<String> args) {
  if (args.length < 2 || args[0].trim().isEmpty || args[1].trim().isEmpty) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exitCode = 64;
    return;
  }

  final name = args[0].trim();
  final style = args[1].trim();
  final palette = _Palette.forStyle(style);

  final envDir = Platform.environment['ICON_OUT_DIR']?.trim();
  final outputDir = Directory(
    envDir == null || envDir.isEmpty ? 'assets/icon' : envDir,
  )..createSync(recursive: true);

  final full = _renderFull(palette);
  final foreground = _renderForeground(palette);

  final fullFile = File('${outputDir.path}/app_icon.png');
  final foregroundFile = File('${outputDir.path}/app_icon_foreground.png');
  fullFile.writeAsBytesSync(img.encodePng(full), flush: true);
  foregroundFile.writeAsBytesSync(img.encodePng(foreground), flush: true);

  stdout.writeln(
    'Generated "${name.trim()}" ($style): ${fullFile.path}, '
    '${foregroundFile.path}',
  );
}

double _clamp01(double value) => value < 0 ? 0 : (value > 1 ? 1 : value);

double _mix(double a, double b, double t) => a + (b - a) * t;

double _smoothstep(double edge0, double edge1, double value) {
  final t = _clamp01((value - edge0) / (edge1 - edge0));
  return t * t * (3 - 2 * t);
}

double _smin(double a, double b, double k) {
  final h = _clamp01(0.5 + 0.5 * (b - a) / k);
  return _mix(b, a, h) - k * h * (1 - h);
}

_Rgb _mixRgb(_Rgb a, _Rgb b, double t) =>
    _Rgb(_mix(a.r, b.r, t), _mix(a.g, b.g, t), _mix(a.b, b.b, t));

int _byte(double value) => (value + 0.5).floor().clamp(0, 255);

double _heartSdf(double x, double y) {
  final left =
      math.sqrt((x + 0.43) * (x + 0.43) + (y + 0.36) * (y + 0.36)) - 0.50;
  final right =
      math.sqrt((x - 0.43) * (x - 0.43) + (y + 0.36) * (y + 0.36)) - 0.50;
  final lobes = _smin(left, right, 0.10);
  final diamond = (x.abs() + (y - 0.26).abs() - 0.66) / math.sqrt2;
  return _smin(lobes, diamond, 0.10);
}

double _taperedCapsule(
  double x,
  double y,
  double x1,
  double y1,
  double r1,
  double x2,
  double y2,
  double r2,
) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final lengthSquared = dx * dx + dy * dy;
  final t = _clamp01(((x - x1) * dx + (y - y1) * dy) / lengthSquared);
  final cx = x1 + t * dx;
  final cy = y1 + t * dy;
  final radius = _mix(r1, r2, t);
  final ox = x - cx;
  final oy = y - cy;
  return math.sqrt(ox * ox + oy * oy) - radius;
}

double _heartAlpha(double x, double y, double scale) {
  var distance = _heartSdf(x, y);
  final spine = _taperedCapsule(x, y, 0.0, -0.62, 0.065, 0.0, 0.70, 0.022);
  distance = math.max(distance, -spine);

  for (final sign in const [-1.0, 1.0]) {
    final upper = _taperedCapsule(
      x,
      y,
      sign * 0.20,
      -0.20,
      0.027,
      sign * 0.64,
      -0.20,
      0.022,
    );
    final lower = _taperedCapsule(
      x,
      y,
      sign * 0.17,
      0.09,
      0.026,
      sign * 0.49,
      0.09,
      0.021,
    );
    distance = math.max(distance, -upper);
    distance = math.max(distance, -lower);
  }

  return 1 - _smoothstep(-_aa / scale, _aa / scale, distance);
}

double _sparkleAlpha(double x, double y) {
  final sx = (x - 0.73) / 0.18;
  final sy = (y + 0.76) / 0.18;
  final sd = math.pow(
    math.pow(sx.abs(), 0.62) + math.pow(sy.abs(), 0.62),
    1 / 0.62,
  );
  return 1 - _smoothstep(1.0 - 0.035, 1.0 + 0.035, sd.toDouble());
}

_Rgb _blend(_Rgb base, _Rgb overlay, double alpha) =>
    _mixRgb(base, overlay, alpha);

_Rgb _compositeSymbol(
  double px,
  double py,
  double centerX,
  double centerY,
  double scale,
  _Palette palette,
  _Rgb base,
) {
  final x = (px - centerX) / scale;
  final y = (py - centerY) / scale;
  var color = base;
  final heart = _heartAlpha(x, y, scale);
  if (heart > 0.001) {
    final t = _clamp01((py - (centerY - 0.86 * scale)) / (1.78 * scale));
    final cream = _mixRgb(palette.creamStart, palette.creamEnd, 0.75 * t);
    color = _blend(color, cream, heart);
  }

  final sparkle = _sparkleAlpha(x, y);
  if (sparkle > 0.001) {
    final gx = px - (centerX + 0.73 * scale);
    final gy = py - (centerY - 0.76 * scale);
    final t = _clamp01(math.sqrt(gx * gx + gy * gy) / (0.18 * scale * 1.6));
    final gold = _mixRgb(palette.goldStart, palette.goldEnd, t);
    color = _blend(color, gold, sparkle);
  }

  return color;
}

img.Image _renderFull(_Palette palette) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  const centerX = 508.0;
  const centerY = 520.0;
  const scale = 318.0;

  for (var py = 0; py < _size; py++) {
    final v = py / (_size - 1);
    for (var px = 0; px < _size; px++) {
      final u = px / (_size - 1);
      var color = _mixRgb(
        palette.backgroundStart,
        palette.backgroundEnd,
        _clamp01(u * 0.55 + v * 0.75),
      );

      final gx = px - 512.0;
      final gy = py - 500.0;
      final glowDistance = math.sqrt(gx * gx + gy * gy) / 720;
      color = _blend(
        color,
        palette.glow,
        0.33 * (1 - _smoothstep(0.0, 1.0, glowDistance)),
      );

      final rx = px - 512.0;
      final ry = py - 528.0;
      final rippleRadius = math.sqrt(rx * rx + ry * ry);
      for (final ring in const [
        (346.0, 0.13),
        (430.0, 0.095),
        (514.0, 0.065),
        (598.0, 0.04),
      ]) {
        final ringAlpha =
            1 - _smoothstep(5, 11, (rippleRadius - ring.$1).abs());
        color = _blend(color, palette.ring, ring.$2 * ringAlpha);
      }

      final x = (px - centerX) / scale;
      final y = (py - centerY) / scale;
      if (x.abs() <= 1.02 && y.abs() <= 1.02) {
        color = _compositeSymbol(
          px.toDouble(),
          py.toDouble(),
          centerX,
          centerY,
          scale,
          palette,
          color,
        );
      }

      image.setPixelRgba(
        px,
        py,
        _byte(color.r),
        _byte(color.g),
        _byte(color.b),
        255,
      );
    }
  }
  return image;
}

img.Image _renderForeground(_Palette palette) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  const centerX = 500.0;
  const centerY = 526.0;
  const scale = 238.0;
  const radius = 328.0;
  const sampleStart = 180;
  const sampleEnd = 844;

  for (var py = sampleStart; py <= sampleEnd; py++) {
    for (var px = sampleStart; px <= sampleEnd; px++) {
      final dx = px - 512.0;
      final dy = py - 512.0;
      final distance = math.sqrt(dx * dx + dy * dy);
      if (distance > radius + 1.5) {
        continue;
      }

      final medallionAlpha =
          1 - _smoothstep(radius - 1.0, radius + 1.0, distance);
      final gradientT = _clamp01(
        ((px - 512.0) + (py - 512.0)) / (2 * radius) * 0.6 + 0.5,
      );
      var color = _mixRgb(
        palette.medallionStart,
        palette.medallionEnd,
        gradientT,
      );

      final gx = px - 500.0;
      final gy = py - 490.0;
      final glowDistance = math.sqrt(gx * gx + gy * gy) / radius;
      color = _blend(
        color,
        palette.medallionGlow,
        0.35 * (1 - _smoothstep(0.0, 1.0, glowDistance)),
      );

      for (final ring in const [(292.0, 0.10), (258.0, 0.065)]) {
        final ringAlpha = 1 - _smoothstep(3, 7, (distance - ring.$1).abs());
        color = _blend(color, palette.medallionRing, ring.$2 * ringAlpha);
      }

      final x = (px - centerX) / scale;
      final y = (py - centerY) / scale;
      if (x.abs() <= 1.02 && y.abs() <= 1.02) {
        color = _compositeSymbol(
          px.toDouble(),
          py.toDouble(),
          centerX,
          centerY,
          scale,
          palette,
          color,
        );
      }

      image.setPixelRgba(
        px,
        py,
        _byte(color.r),
        _byte(color.g),
        _byte(color.b),
        _byte(255 * medallionAlpha),
      );
    }
  }
  return image;
}
