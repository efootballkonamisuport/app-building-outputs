// Generates the launcher icon for the habit tracker.
//
// Usage: dart run tool/icon_gen.dart <display name> <design style>
//
// The symbol is a daily progress ring with a gap, a marker dot in the gap and
// a bold check mark in the center: a checklist meeting a streak tracker.
// Everything is drawn procedurally so the output is deterministic.
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const double _cx = 512;
const double _cy = 512;
const double _ringRadius = 250;
const double _ringStart = -80;
const double _ringSweep = 296;

const List<int> _deep = <int>[10, 42, 33];
const List<int> _accent = <int>[155, 231, 196];
const List<int> _ink = <int>[247, 255, 250];

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final String style = args.length > 1 ? args[1] : 'modern';
  final bool darker = style.toLowerCase().contains('dark');

  stdout.writeln('Generating launcher icon for "$name" ($style)');

  final background = img.Image(width: _size, height: _size, numChannels: 4);
  _paintBackground(background, darker);
  _paintSymbol(background);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  _paintSymbol(foreground);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Wrote ${directory.path}/app_icon.png');
  stdout.writeln('Wrote ${directory.path}/app_icon_foreground.png');
}

void _paintBackground(img.Image image, bool darker) {
  final List<int> top = darker ? <int>[12, 48, 38] : <int>[34, 116, 89];
  final List<int> bottom = darker ? <int>[6, 26, 20] : <int>[11, 48, 37];

  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    final r = (top[0] + (bottom[0] - top[0]) * t).round();
    final g = (top[1] + (bottom[1] - top[1]) * t).round();
    final b = (top[2] + (bottom[2] - top[2]) * t).round();
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: img.ColorRgba8(r, g, b, 255),
      alphaBlend: false,
    );
  }

  // Soft mint glow in the upper left.
  _glow(image, 300, 260, 560, _accent, 0.5);
  // Subtle deeper pool in the lower right.
  _glow(image, 820, 850, 460, _deep, 0.35);

  // Decorative arcs that hint at ongoing progress.
  _arc(
    image,
    cx: 880,
    cy: 900,
    radius: 400,
    startDeg: 140,
    sweepDeg: 200,
    thickness: 74,
    rgb: _accent,
    alpha: 0.11,
  );
  _arc(
    image,
    cx: 100,
    cy: 70,
    radius: 230,
    startDeg: 0,
    sweepDeg: 360,
    thickness: 20,
    rgb: _ink,
    alpha: 0.07,
  );
  _arc(
    image,
    cx: 880,
    cy: 140,
    radius: 150,
    startDeg: 0,
    sweepDeg: 360,
    thickness: 28,
    rgb: _ink,
    alpha: 0.08,
  );
}

void _paintSymbol(img.Image image) {
  // Progress ring with a gap in the upper left.
  _arc(
    image,
    cx: _cx,
    cy: _cy,
    radius: _ringRadius,
    startDeg: _ringStart,
    sweepDeg: _ringSweep,
    thickness: 58,
    rgb: _deep,
    alpha: 1,
  );
  _arc(
    image,
    cx: _cx,
    cy: _cy,
    radius: _ringRadius,
    startDeg: _ringStart,
    sweepDeg: _ringSweep,
    thickness: 44,
    rgb: _accent,
    alpha: 1,
  );

  // Marker dot sitting in the gap of the ring.
  final gapAngle = _rad(_ringStart + _ringSweep + 32);
  final dotX = _cx + _ringRadius * math.cos(gapAngle);
  final dotY = _cy + _ringRadius * math.sin(gapAngle);
  _disc(image, dotX, dotY, 30, _deep, 1);
  _disc(image, dotX, dotY, 21, _accent, 1);

  // Bold check mark, with a dark keyline for contrast on any backdrop.
  const double ax = 406;
  const double ay = 520;
  const double bx = 482;
  const double by = 596;
  const double cx2 = 636;
  const double cy2 = 428;

  _line(image, ax, ay, bx, by, 88, _deep, 1);
  _line(image, bx, by, cx2, cy2, 88, _deep, 1);
  _line(image, ax, ay, bx, by, 58, _ink, 1);
  _line(image, bx, by, cx2, cy2, 58, _ink, 1);
}

double _rad(double degrees) => degrees * math.pi / 180;

void _blendPixel(
  img.Image image,
  int x,
  int y,
  List<int> rgb,
  double alpha,
) {
  if (x < 0 || y < 0 || x >= image.width || y >= image.height) {
    return;
  }
  if (alpha <= 0) {
    return;
  }
  if (alpha > 1) {
    alpha = 1;
  }

  final dst = image.getPixel(x, y);
  final dstAlpha = dst.a / 255.0;
  final outAlpha = alpha + dstAlpha * (1 - alpha);
  if (outAlpha <= 0) {
    image.setPixelRgba(x, y, 0, 0, 0, 0);
    return;
  }

  final r = (rgb[0] * alpha + dst.r * dstAlpha * (1 - alpha)) / outAlpha;
  final g = (rgb[1] * alpha + dst.g * dstAlpha * (1 - alpha)) / outAlpha;
  final b = (rgb[2] * alpha + dst.b * dstAlpha * (1 - alpha)) / outAlpha;
  image.setPixelRgba(
    x,
    y,
    r.round().clamp(0, 255),
    g.round().clamp(0, 255),
    b.round().clamp(0, 255),
    (outAlpha * 255).round().clamp(0, 255),
  );
}

double _coverage(double distance) => (0.5 - distance).clamp(0.0, 1.0);

void _glow(
  img.Image image,
  double cx,
  double cy,
  double radius,
  List<int> rgb,
  double strength,
) {
  final x0 = (cx - radius).floor().clamp(0, image.width - 1);
  final x1 = (cx + radius).ceil().clamp(0, image.width - 1);
  final y0 = (cy - radius).floor().clamp(0, image.height - 1);
  final y1 = (cy + radius).ceil().clamp(0, image.height - 1);

  for (var y = y0; y <= y1; y++) {
    for (var x = x0; x <= x1; x++) {
      final dx = x + 0.5 - cx;
      final dy = y + 0.5 - cy;
      final d = math.sqrt(dx * dx + dy * dy) / radius;
      if (d < 1) {
        final falloff = (1 - d) * (1 - d);
        _blendPixel(image, x, y, rgb, falloff * strength);
      }
    }
  }
}

void _disc(
  img.Image image,
  double cx,
  double cy,
  double radius,
  List<int> rgb,
  double alpha,
) {
  final x0 = (cx - radius - 2).floor().clamp(0, image.width - 1);
  final x1 = (cx + radius + 2).ceil().clamp(0, image.width - 1);
  final y0 = (cy - radius - 2).floor().clamp(0, image.height - 1);
  final y1 = (cy + radius + 2).ceil().clamp(0, image.height - 1);

  for (var y = y0; y <= y1; y++) {
    for (var x = x0; x <= x1; x++) {
      final dx = x + 0.5 - cx;
      final dy = y + 0.5 - cy;
      final d = math.sqrt(dx * dx + dy * dy) - radius;
      final cov = _coverage(d);
      if (cov > 0) {
        _blendPixel(image, x, y, rgb, cov * alpha);
      }
    }
  }
}

double _segmentDistance(
  double px,
  double py,
  double x1,
  double y1,
  double x2,
  double y2,
) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final lengthSquared = dx * dx + dy * dy;
  if (lengthSquared == 0) {
    return math.sqrt((px - x1) * (px - x1) + (py - y1) * (py - y1));
  }
  final t = (((px - x1) * dx + (py - y1) * dy) / lengthSquared).clamp(0.0, 1.0);
  final qx = x1 + t * dx;
  final qy = y1 + t * dy;
  return math.sqrt((px - qx) * (px - qx) + (py - qy) * (py - qy));
}

void _line(
  img.Image image,
  double x1,
  double y1,
  double x2,
  double y2,
  double thickness,
  List<int> rgb,
  double alpha,
) {
  final half = thickness / 2;
  final x0 = (math.min(x1, x2) - half - 2).floor().clamp(0, image.width - 1);
  final xEnd = (math.max(x1, x2) + half + 2).ceil().clamp(0, image.width - 1);
  final y0 = (math.min(y1, y2) - half - 2).floor().clamp(0, image.height - 1);
  final yEnd = (math.max(y1, y2) + half + 2).ceil().clamp(0, image.height - 1);

  for (var y = y0; y <= yEnd; y++) {
    for (var x = x0; x <= xEnd; x++) {
      final d = _segmentDistance(x + 0.5, y + 0.5, x1, y1, x2, y2) - half;
      final cov = _coverage(d);
      if (cov > 0) {
        _blendPixel(image, x, y, rgb, cov * alpha);
      }
    }
  }
}

void _arc(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required double startDeg,
  required double sweepDeg,
  required double thickness,
  required List<int> rgb,
  required double alpha,
}) {
  final half = thickness / 2;
  final outer = radius + half + 2;
  final x0 = (cx - outer).floor().clamp(0, image.width - 1);
  final x1 = (cx + outer).ceil().clamp(0, image.width - 1);
  final y0 = (cy - outer).floor().clamp(0, image.height - 1);
  final y1 = (cy + outer).ceil().clamp(0, image.height - 1);

  final startRad = _rad(startDeg);
  final endRad = _rad(startDeg + sweepDeg);
  final startX = cx + radius * math.cos(startRad);
  final startY = cy + radius * math.sin(startRad);
  final endX = cx + radius * math.cos(endRad);
  final endY = cy + radius * math.sin(endRad);
  final full = sweepDeg >= 360;

  for (var y = y0; y <= y1; y++) {
    for (var x = x0; x <= x1; x++) {
      final px = x + 0.5;
      final py = y + 0.5;
      final dx = px - cx;
      final dy = py - cy;
      final dist = math.sqrt(dx * dx + dy * dy);
      final angle = math.atan2(dy, dx) * 180 / math.pi;
      final delta = (angle - startDeg) % 360;

      double d;
      if (full || delta <= sweepDeg) {
        d = (dist - radius).abs() - half;
      } else {
        final dStart = math.sqrt(
          (px - startX) * (px - startX) + (py - startY) * (py - startY),
        );
        final dEnd = math.sqrt(
          (px - endX) * (px - endX) + (py - endY) * (py - endY),
        );
        d = math.min(dStart, dEnd) - half;
      }

      final cov = _coverage(d);
      if (cov > 0) {
        _blendPixel(image, x, y, rgb, cov * alpha);
      }
    }
  }
}
