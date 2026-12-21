import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvas = 1024;

const List<int> _cream = [255, 248, 236];
const List<int> _teal = [19, 107, 87];
const List<int> _ink = [33, 70, 62];
const List<int> _mutedInk = [139, 154, 148];
const List<int> _coral = [224, 122, 76];

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exitCode = 64;
    return;
  }

  final name = args[0];
  final style = args[1];
  final lowerStyle = style.toLowerCase();
  final bold =
      lowerStyle.contains('bold') ||
      lowerStyle.contains('playful') ||
      lowerStyle.contains('expressive') ||
      lowerStyle.contains('vibrant');
  final calm =
      lowerStyle.contains('calm') ||
      lowerStyle.contains('soft') ||
      lowerStyle.contains('minimal');

  final fullIcon = _drawIcon(bold: bold, calm: calm, transparent: false);
  final foreground = _drawIcon(bold: bold, calm: calm, transparent: true);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File(
    '${directory.path}/app_icon.png',
  ).writeAsBytesSync(img.encodePng(fullIcon));
  File(
    '${directory.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated $name icon in $style style at ${directory.path}',
  );
}

img.Image _drawIcon({
  required bool bold,
  required bool calm,
  required bool transparent,
}) {
  final image = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );

  if (!transparent) {
    _paintBackground(image, bold: bold, calm: calm);
  }
  _paintChecklistSymbol(image);
  return image;
}

void _paintBackground(img.Image image, {required bool bold, required bool calm}) {
  const start = [8, 76, 65];
  final end = calm ? const [24, 116, 98] : const [31, 142, 111];

  for (var y = 0; y < _canvas; y++) {
    final ny = y / (_canvas - 1);
    for (var x = 0; x < _canvas; x++) {
      final nx = x / (_canvas - 1);
      final t = (nx * 0.42 + ny * 0.58).clamp(0.0, 1.0);
      final eased = t * t * (3 - 2 * t);
      image.setPixelRgba(
        x,
        y,
        _mix(start[0], end[0], eased),
        _mix(start[1], end[1], eased),
        _mix(start[2], end[2], eased),
        255,
      );
    }
  }

  final sunRadius = bold ? 345 : (calm ? 255 : 300);
  img.fillCircle(
    image,
    x: 962,
    y: 64,
    radius: sunRadius,
    color: _rgba(246, 188, 96, bold ? 255 : 238),
    antialias: true,
  );

  final mintRadius = bold ? 365 : (calm ? 285 : 320);
  img.fillCircle(
    image,
    x: 24,
    y: 1012,
    radius: mintRadius,
    color: _rgba(64, 180, 150, calm ? 170 : 225),
    antialias: true,
  );

  img.fillCircle(
    image,
    x: 884,
    y: 882,
    radius: 22,
    color: _rgba(246, 188, 96, 230),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 148,
    y: 250,
    radius: 15,
    color: _rgba(255, 248, 236, 215),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 184,
    y: 306,
    radius: 8,
    color: _rgba(255, 248, 236, 170),
    antialias: true,
  );
}

void _paintChecklistSymbol(img.Image image) {
  final cream = _rgb(_cream);
  final teal = _rgb(_teal);
  final ink = _rgb(_ink);
  final mutedInk = _rgb(_mutedInk);
  final coral = _rgb(_coral);

  img.fillRect(
    image,
    x1: 236,
    y1: 228,
    x2: 788,
    y2: 848,
    radius: 116,
    color: _rgba(4, 34, 28, 28),
  );
  img.fillRect(
    image,
    x1: 240,
    y1: 222,
    x2: 784,
    y2: 840,
    radius: 110,
    color: _rgba(4, 34, 28, 46),
  );
  img.fillRect(
    image,
    x1: 246,
    y1: 212,
    x2: 778,
    y2: 810,
    radius: 104,
    color: cream,
  );

  const rows = [
    (370, 700, true),
    (512, 668, true),
    (654, 636, false),
  ];

  for (final row in rows) {
    final y = row.$1;
    final lineEnd = row.$2;
    final checked = row.$3;

    if (checked) {
      img.fillCircle(
        image,
        x: 372,
        y: y,
        radius: 52,
        color: teal,
        antialias: true,
      );
      _paintCheckMark(image, 372, y, cream);
      img.fillRect(
        image,
        x1: 462,
        y1: y - 15,
        x2: lineEnd,
        y2: y + 14,
        radius: 14,
        color: ink,
      );
    } else {
      img.fillCircle(
        image,
        x: 372,
        y: y,
        radius: 52,
        color: coral,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: 372,
        y: y,
        radius: 39,
        color: cream,
        antialias: true,
      );
      img.fillRect(
        image,
        x1: 462,
        y1: y - 15,
        x2: lineEnd,
        y2: y + 14,
        radius: 14,
        color: mutedInk,
      );
    }
  }
}

void _paintCheckMark(img.Image image, int cx, int cy, img.Color color) {
  const radius = 8.0;
  final ax = (cx - 27).toDouble();
  final ay = (cy + 2).toDouble();
  final bx = (cx - 8).toDouble();
  final by = (cy + 21).toDouble();
  final dx = (cx + 30).toDouble();
  final dy = (cy - 22).toDouble();

  final minX = math.max(0, (math.min(ax, dx) - radius - 2).floor());
  final maxX = math.min(
    image.width - 1,
    (math.max(ax, dx) + radius + 2).ceil(),
  );
  final minY = math.max(0, (math.min(ay, dy) - radius - 2).floor());
  final maxY = math.min(
    image.height - 1,
    (math.max(ay, dy) + radius + 2).ceil(),
  );

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final d1 = _distanceToSegment(x + 0.5, y + 0.5, ax, ay, bx, by);
      final d2 = _distanceToSegment(x + 0.5, y + 0.5, bx, by, dx, dy);
      final coverage = (radius + 0.5 - math.min(d1, d2)).clamp(0.0, 1.0);
      if (coverage <= 0) continue;

      final pixel = image.getPixel(x, y);
      final inverse = 1.0 - coverage;
      pixel
        ..r = (pixel.r * inverse + color.r * coverage).round()
        ..g = (pixel.g * inverse + color.g * coverage).round()
        ..b = (pixel.b * inverse + color.b * coverage).round()
        ..a = (pixel.a + (255 - pixel.a) * coverage).round();
    }
  }
}

double _distanceToSegment(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
) {
  final vx = bx - ax;
  final vy = by - ay;
  final lengthSquared = vx * vx + vy * vy;
  var t = lengthSquared == 0
      ? 0.0
      : ((px - ax) * vx + (py - ay) * vy) / lengthSquared;
  t = t.clamp(0.0, 1.0);
  final nearestX = ax + vx * t;
  final nearestY = ay + vy * t;
  final dx = px - nearestX;
  final dy = py - nearestY;
  return math.sqrt(dx * dx + dy * dy);
}

int _mix(int from, int to, double t) => (from + (to - from) * t).round();

img.ColorRgba8 _rgb(List<int> channels) =>
    img.ColorRgba8(channels[0], channels[1], channels[2], 255);

img.ColorRgba8 _rgba(int r, int g, int b, int a) => img.ColorRgba8(r, g, b, a);
