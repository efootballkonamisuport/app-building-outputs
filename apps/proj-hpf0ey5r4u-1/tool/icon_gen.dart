import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const int _samples = 3;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'LensFlow';
  final style = args.length > 1 ? args[1] : 'signature';
  final dir = Directory('assets/icon')..createSync(recursive: true);

  final icon = _render(name: name, style: style, foreground: false);
  File('${dir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));

  final foreground = _render(name: name, style: style, foreground: true);
  File(
    '${dir.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'LensFlow icon generated for "$name" ($style): '
    'assets/icon/app_icon.png + assets/icon/app_icon_foreground.png',
  );
}

int _stableHash(String value) {
  var hash = 2166136261;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

img.Image _render({
  required String name,
  required String style,
  required bool foreground,
}) {
  final seed = _stableHash('$name|$style');
  final accents = <List<int>>[
    [255, 196, 107],
    [255, 150, 178],
    [124, 232, 208],
  ];
  final accent = accents[seed % accents.length];
  final image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );

  const cx = _size / 2;
  const cy = _size / 2;
  final radius = foreground ? 166.0 : 296.0;
  const left = 282.0;
  const top = 282.0;
  const right = 742.0;
  const bottom = 742.0;
  const tileRadius = 132.0;
  final out = List<double>.filled(4, 0);

  for (var py = 0; py < _size; py++) {
    for (var px = 0; px < _size; px++) {
      var premulR = 0.0;
      var premulG = 0.0;
      var premulB = 0.0;
      var sumA = 0.0;
      const total = _samples * _samples;

      for (var sy = 0; sy < _samples; sy++) {
        for (var sx = 0; sx < _samples; sx++) {
          final x = px + (sx + 0.5) / _samples;
          final y = py + (sy + 0.5) / _samples;

          var baseA = 1.0;
          if (foreground) {
            baseA = _insideRoundedRect(
              x,
              y,
              left,
              top,
              right,
              bottom,
              tileRadius,
            )
                ? 1.0
                : 0.0;
          }
          final base = _gradientAt(x, y);
          _symbolSample(x, y, cx, cy, radius, accent, out);
          final overA = out[3];
          if (overA <= 0 && baseA <= 0) continue;

          final outA = overA + baseA * (1 - overA);
          premulR += out[0] * overA + base[0] * baseA * (1 - overA);
          premulG += out[1] * overA + base[1] * baseA * (1 - overA);
          premulB += out[2] * overA + base[2] * baseA * (1 - overA);
          sumA += outA;
        }
      }

      final alpha = sumA / total;
      if (alpha <= 0.0001) {
        image.setPixelRgba(px, py, 0, 0, 0, 0);
      } else {
        image.setPixelRgba(
          px,
          py,
          (255 * premulR / sumA).round().clamp(0, 255),
          (255 * premulG / sumA).round().clamp(0, 255),
          (255 * premulB / sumA).round().clamp(0, 255),
          (alpha * 255).round().clamp(0, 255),
        );
      }
    }
  }
  return image;
}

bool _insideRoundedRect(
  double x,
  double y,
  double left,
  double top,
  double right,
  double bottom,
  double radius,
) {
  if (x < left || x > right || y < top || y > bottom) return false;
  final dx = math.max(math.max(left + radius - x, 0.0), x - (right - radius));
  final dy = math.max(math.max(top + radius - y, 0.0), y - (bottom - radius));
  return dx * dx + dy * dy <= radius * radius;
}

/// Base gradient for the icon: indigo dusk to berry to coral sunset.
List<double> _gradientAt(double x, double y) {
  final t = ((x + y) / (2 * (_size - 1))).clamp(0.0, 1.0);
  const stops = [
    [43, 27, 110],
    [178, 52, 82],
    [228, 90, 46],
  ];
  if (t < 0.5) {
    return _mix(stops[0], stops[1], t / 0.5);
  }
  return _mix(stops[1], stops[2], (t - 0.5) / 0.5);
}

List<double> _mix(List<int> a, List<int> b, double t) {
  return [
    (a[0] + (b[0] - a[0]) * t) / 255,
    (a[1] + (b[1] - a[1]) * t) / 255,
    (a[2] + (b[2] - a[2]) * t) / 255,
  ];
}

/// Writes one premultiplied-style RGBA sample of the lens-and-play mark into
/// [out]: [r, g, b, a] with rgb in 0..1 and alpha in 0..1.
void _symbolSample(
  double x,
  double y,
  double cx,
  double cy,
  double r,
  List<int> accent,
  List<double> out,
) {
  const cream = [1.0, 0.972, 0.933];
  const ink = [0.078, 0.051, 0.106];
  const coral = [0.925, 0.329, 0.196];

  final dx = x - cx;
  final dy = y - cy;
  final distance = math.sqrt(dx * dx + dy * dy);

  // Soft ink halo so the cream ring separates from any launcher wallpaper.
  final halo = (0.24 * (1 - ((distance - r) / (r * 0.32)).clamp(0.0, 1.0)));
  out[0] = ink[0];
  out[1] = ink[1];
  out[2] = ink[2];
  out[3] = halo;

  // Amber "light spark" in the upper-right, like a glint on a lens.
  final sparkX = x - (cx + r * 0.86);
  final sparkY = y - (cy - r * 0.70);
  final sparkR = r * 0.115;
  if (sparkX * sparkX + sparkY * sparkY <= sparkR * sparkR) {
    out[0] = accent[0] / 255;
    out[1] = accent[1] / 255;
    out[2] = accent[2] / 255;
    out[3] = 1.0;
    return;
  }

  if (distance > r) return;

  if (distance > r * 0.80) {
    out[0] = cream[0];
    out[1] = cream[1];
    out[2] = cream[2];
    out[3] = 1.0;
    return;
  }

  if (distance > r * 0.54) {
    out[0] = ink[0];
    out[1] = ink[1];
    out[2] = ink[2];
    out[3] = 1.0;
    return;
  }

  // Warm pupil with a cream play triangle: the "reels" heartbeat.
  final ax = dx / r;
  final ay = dy / r;
  final inTriangle =
      _insideTriangle(ax, ay, -0.14, -0.27, -0.14, 0.27, 0.29, 0.0);
  if (inTriangle) {
    out[0] = cream[0];
    out[1] = cream[1];
    out[2] = cream[2];
  } else {
    out[0] = coral[0];
    out[1] = coral[1];
    out[2] = coral[2];
  }
  out[3] = 1.0;
}

bool _insideTriangle(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
  double cx,
  double cy,
) {
  final d1 = (px - bx) * (ay - by) - (ax - bx) * (py - by);
  final d2 = (px - cx) * (by - cy) - (bx - cx) * (py - cy);
  final d3 = (px - ax) * (cy - ay) - (cx - ax) * (py - ay);
  final hasNeg = d1 < 0 || d2 < 0 || d3 < 0;
  final hasPos = d1 > 0 || d2 > 0 || d3 > 0;
  return !(hasNeg && hasPos);
}
