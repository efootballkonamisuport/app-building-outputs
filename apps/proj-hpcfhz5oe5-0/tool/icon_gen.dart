import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const int _work = 2048;
const double _scale = _work / _size;

class _Pt {
  const _Pt(this.x, this.y);
  final double x;
  final double y;
}

int _stableHash(String input) {
  var hash = 2166136261;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

double _rad(double degrees) => degrees * math.pi / 180;

img.Color _rgb(int r, int g, int b, [int a = 255]) => img.ColorRgba8(r, g, b, a);

img.Color _lerpColor(img.Color a, img.Color b, double t) {
  final clamped = t.clamp(0.0, 1.0);
  return _rgb(
    (a.r + (b.r - a.r) * clamped).round(),
    (a.g + (b.g - a.g) * clamped).round(),
    (a.b + (b.b - a.b) * clamped).round(),
    (a.a + (b.a - a.a) * clamped).round(),
  );
}

void _fillVerticalGradient(img.Image image, img.Color top, img.Color bottom) {
  for (var y = 0; y < image.height; y++) {
    final t = y / (image.height - 1);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: image.width - 1,
      y2: y,
      color: _lerpColor(top, bottom, t),
    );
  }
}

void _fillGradientDisc(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required img.Color top,
  required img.Color bottom,
}) {
  final minX = math.max(0, (cx - radius).floor());
  final maxX = math.min(image.width - 1, (cx + radius).ceil());
  final minY = math.max(0, (cy - radius).floor());
  final maxY = math.min(image.height - 1, (cy + radius).ceil());
  final radiusSquared = radius * radius;
  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final dx = x - cx;
      final dy = y - cy;
      if (dx * dx + dy * dy > radiusSquared) {
        continue;
      }
      final t = 0.5 + (dx * 0.34 + dy * 0.66) / (radius * 2);
      final color = _lerpColor(top, bottom, t);
      image.setPixelRgba(x, y, color.r, color.g, color.b, color.a);
    }
  }
}

void _drawArc(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required double startDeg,
  required double sweepDeg,
  required double thickness,
  required img.Color color,
}) {
  const stepDeg = 1.4;
  final steps = (sweepDeg / stepDeg).ceil();
  img.Point? previous;
  img.Point? first;
  img.Point? last;
  for (var i = 0; i <= steps; i++) {
    final angle = _rad(startDeg + sweepDeg * i / steps);
    final point = img.Point(
      (cx + radius * math.cos(angle)).round(),
      (cy + radius * math.sin(angle)).round(),
    );
    first ??= point;
    last = point;
    if (previous != null) {
      img.drawLine(
        image,
        x1: previous.x.round(),
        y1: previous.y.round(),
        x2: point.x.round(),
        y2: point.y.round(),
        color: color,
        thickness: thickness.round(),
      );
    }
    previous = point;
  }
  final capRadius = (thickness / 2).round();
  if (first != null) {
    img.fillCircle(
      image,
      x: first.x.round(),
      y: first.y.round(),
      radius: capRadius,
      color: color,
    );
  }
  if (last != null) {
    img.fillCircle(
      image,
      x: last.x.round(),
      y: last.y.round(),
      radius: capRadius,
      color: color,
    );
  }
}

void _drawFlame(
  img.Image image, {
  required _Pt tip,
  required _Pt left,
  required _Pt bottom,
  required _Pt right,
  required _Pt rightControl1,
  required _Pt rightControl2,
  required _Pt leftControl1,
  required _Pt leftControl2,
  required _Pt bottomLeftControl1,
  required _Pt bottomLeftControl2,
  required _Pt bottomRightControl1,
  required _Pt bottomRightControl2,
  required img.Color color,
}) {
  final points = <img.Point>[];

  void addCubic(_Pt a, _Pt b, _Pt c, _Pt d) {
    const steps = 26;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final u = 1 - t;
      final x = u * u * u * a.x + 3 * u * u * t * b.x + 3 * u * t * t * c.x + t * t * t * d.x;
      final y = u * u * u * a.y + 3 * u * u * t * b.y + 3 * u * t * t * c.y + t * t * t * d.y;
      points.add(img.Point((x * _scale).round(), (y * _scale).round()));
    }
  }

  addCubic(tip, leftControl1, leftControl2, left);
  addCubic(left, bottomLeftControl1, bottomLeftControl2, bottom);
  addCubic(bottom, bottomRightControl1, bottomRightControl2, right);
  addCubic(right, rightControl1, rightControl2, tip);
  img.fillPolygon(image, vertices: points, color: color);
}

void _drawSymbol(
  img.Image image, {
  required double startDeg,
  required double sweepDeg,
}) {
  final cx = 512.0 * _scale;
  final cy = 512.0 * _scale;

  // Soft circular badge that keeps the mark legible on any adaptive background.
  final badgeOuter = 314.0 * _scale;
  final badgeInner = 300.0 * _scale;
  img.fillCircle(
    image,
    x: cx.round(),
    y: cy.round(),
    radius: badgeOuter.round(),
    color: _rgb(31, 122, 96),
  );
  _fillGradientDisc(
    image,
    cx: cx,
    cy: cy,
    radius: badgeInner,
    top: _rgb(28, 106, 82),
    bottom: _rgb(11, 58, 44),
  );

  // Streak ring: an intentional gap at the top holds a warm milestone dot.
  final ringRadius = 250.0 * _scale;
  final ringThickness = 55.0 * _scale;
  _drawArc(
    image,
    cx: cx,
    cy: cy,
    radius: ringRadius,
    startDeg: startDeg,
    sweepDeg: sweepDeg,
    thickness: ringThickness,
    color: _rgb(233, 252, 240),
  );

  final gapCenterDeg = startDeg + sweepDeg + (360 - sweepDeg) / 2;
  final dotAngle = _rad(gapCenterDeg);
  final dotRadius = 22.0 * _scale;
  img.fillCircle(
    image,
    x: (cx + ringRadius * math.cos(dotAngle)).round(),
    y: (cy + ringRadius * math.sin(dotAngle)).round(),
    radius: dotRadius.round(),
    color: _rgb(255, 193, 90),
  );

  // Flame: the daily streak, rendered with a warm core and a lighter heart.
  _drawFlame(
    image,
    tip: const _Pt(526, 330),
    left: const _Pt(400, 534),
    bottom: const _Pt(512, 662),
    right: const _Pt(624, 530),
    leftControl1: const _Pt(476, 414),
    leftControl2: const _Pt(400, 450),
    bottomLeftControl1: const _Pt(400, 606),
    bottomLeftControl2: const _Pt(448, 662),
    bottomRightControl1: const _Pt(578, 662),
    bottomRightControl2: const _Pt(624, 604),
    rightControl1: const _Pt(620, 454),
    rightControl2: const _Pt(562, 396),
    color: _rgb(255, 178, 70),
  );
  _drawFlame(
    image,
    tip: const _Pt(519, 455),
    left: const _Pt(438, 586),
    bottom: const _Pt(512, 640),
    right: const _Pt(586, 584),
    leftControl1: const _Pt(486, 518),
    leftControl2: const _Pt(438, 548),
    bottomLeftControl1: const _Pt(438, 618),
    bottomLeftControl2: const _Pt(472, 640),
    bottomRightControl1: const _Pt(552, 640),
    bottomRightControl2: const _Pt(586, 618),
    rightControl1: const _Pt(584, 542),
    rightControl2: const _Pt(548, 502),
    color: _rgb(255, 227, 163),
  );
}

img.Image _buildForeground({
  required double startDeg,
  required double sweepDeg,
}) {
  final image = img.Image(width: _work, height: _work, numChannels: 4);
  _drawSymbol(image, startDeg: startDeg, sweepDeg: sweepDeg);
  return img.copyResize(
    image,
    width: _size,
    height: _size,
    interpolation: img.Interpolation.cubic,
  );
}

img.Image _buildAppIcon({
  required double startDeg,
  required double sweepDeg,
}) {
  final image = img.Image(width: _work, height: _work, numChannels: 4);
  _fillVerticalGradient(image, _rgb(28, 102, 82), _rgb(8, 42, 34));

  // Large tonal shapes give the icon depth without adding visual noise.
  img.fillCircle(
    image,
    x: (_work * 0.86).round(),
    y: (_work * 0.10).round(),
    radius: (_work * 0.30).round(),
    color: _rgb(255, 255, 255, 14),
  );
  img.fillCircle(
    image,
    x: (_work * 0.08).round(),
    y: (_work * 0.92).round(),
    radius: (_work * 0.32).round(),
    color: _rgb(2, 20, 15, 64),
  );

  _drawSymbol(image, startDeg: startDeg, sweepDeg: sweepDeg);
  return img.copyResize(
    image,
    width: _size,
    height: _size,
    interpolation: img.Interpolation.cubic,
  );
}

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <display name> <style>');
    exitCode = 64;
    return;
  }

  final name = args[0];
  final style = args[1];
  final seed = _stableHash('$name|$style');
  final jitter = ((seed % 17) - 8) * 0.7;
  final startDeg = -50.0 + jitter;
  const sweepDeg = 292.0;

  final appIcon = _buildAppIcon(startDeg: startDeg, sweepDeg: sweepDeg);
  final foreground = _buildForeground(startDeg: startDeg, sweepDeg: sweepDeg);

  final outputDir = Directory('assets/icon')..createSync(recursive: true);
  File('${outputDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(appIcon));
  File('${outputDir.path}/app_icon_foreground.png').writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated Assets for "$name" (${appIcon.width}x${appIcon.height}).');
}
