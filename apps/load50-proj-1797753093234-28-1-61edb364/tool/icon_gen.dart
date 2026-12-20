import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

final img.ColorRgba8 _card = img.ColorRgba8(247, 248, 255, 255);
final img.ColorRgba8 _ink = img.ColorRgba8(42, 61, 104, 255);
final img.ColorRgba8 _primary = img.ColorRgba8(63, 91, 150, 255);
final img.ColorRgba8 _success = img.ColorRgba8(47, 125, 90, 255);
final img.ColorRgba8 _muted = img.ColorRgba8(185, 197, 227, 255);
final img.ColorRgba8 _mutedInk = img.ColorRgba8(195, 205, 230, 255);
final img.ColorRgba8 _accent = img.ColorRgba8(229, 139, 91, 255);

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exitCode = 64;
    return;
  }

  final String name = args[0];
  final String style = args[1];
  final int seed = _stableHash('$name|$style');

  final img.Image icon = _renderIcon(seed);
  final img.Image foreground = _renderForeground(seed);

  final Directory output = Directory('assets/icon');
  output.createSync(recursive: true);

  final File iconFile = File('${output.path}/app_icon.png');
  final File foregroundFile = File(
    '${output.path}/app_icon_foreground.png',
  );
  iconFile.writeAsBytesSync(img.encodePng(icon));
  foregroundFile.writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Wrote ${iconFile.path} (${icon.width}x${icon.height}, opaque)',
  );
  stdout.writeln(
    'Wrote ${foregroundFile.path} (${foreground.width}x${foreground.height}, transparent)',
  );
}

img.Image _renderIcon(int seed) {
  final img.Image image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _paintGradient(image, seed);
  _paintBackdrop(image, seed);
  _paintChecklist(image);
  return image;
}

img.Image _renderForeground(int seed) {
  final img.Image image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _paintChecklist(image);
  return image;
}

void _paintGradient(img.Image image, int seed) {
  final bool mirrored = seed.isEven;
  const List<int> top = <int>[73, 107, 174];
  const List<int> bottom = <int>[34, 57, 111];

  for (int y = 0; y < _size; y++) {
    final double ty = y / (_size - 1);
    for (int x = 0; x < _size; x++) {
      final double tx = mirrored ? 1 - x / (_size - 1) : x / (_size - 1);
      final double t = (ty * 0.72 + tx * 0.28).clamp(0.0, 1.0);
      image.setPixelRgba(
        x,
        y,
        _mix(top[0], bottom[0], t),
        _mix(top[1], bottom[1], t),
        _mix(top[2], bottom[2], t),
        255,
      );
    }
  }
}

int _mix(int start, int end, double t) {
  return (start + (end - start) * t).round();
}

void _paintBackdrop(img.Image image, int seed) {
  final bool mirrored = seed.isEven;
  img.fillCircle(
    image,
    x: mirrored ? 812 : 196,
    y: 186,
    radius: 286,
    color: img.ColorRgba8(255, 255, 255, 22),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: mirrored ? 196 : 844,
    y: 874,
    radius: 238,
    color: img.ColorRgba8(79, 190, 140, 72),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: mirrored ? 148 : 884,
    y: 338,
    radius: 20,
    color: img.ColorRgba8(255, 255, 255, 42),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: mirrored ? 204 : 834,
    y: 398,
    radius: 9,
    color: img.ColorRgba8(255, 255, 255, 60),
    antialias: true,
  );
}

void _paintChecklist(img.Image image) {
  img.fillRect(
    image,
    x1: 246,
    y1: 238,
    x2: 790,
    y2: 842,
    radius: 112,
    color: img.ColorRgba8(9, 20, 48, 82),
  );

  img.fillRect(
    image,
    x1: 240,
    y1: 208,
    x2: 784,
    y2: 820,
    radius: 108,
    color: _card,
  );

  img.fillRect(
    image,
    x1: 624,
    y1: 184,
    x2: 744,
    y2: 246,
    radius: 25,
    color: _accent,
  );

  _paintRow(
    image,
    centerY: 350,
    circle: _primary,
    barEnd: 712,
    checked: true,
  );
  _paintRow(
    image,
    centerY: 514,
    circle: _success,
    barEnd: 684,
    checked: true,
  );
  _paintRow(
    image,
    centerY: 678,
    circle: _muted,
    barEnd: 658,
    checked: false,
  );
}

void _paintRow(
  img.Image image, {
  required int centerY,
  required img.Color circle,
  required int barEnd,
  required bool checked,
}) {
  const int circleX = 348;
  const int radius = 58;

  img.fillCircle(
    image,
    x: circleX,
    y: centerY,
    radius: radius,
    color: circle,
    antialias: true,
  );

  if (!checked) {
    img.fillCircle(
      image,
      x: circleX,
      y: centerY,
      radius: 43,
      color: _card,
      antialias: true,
    );
  }

  img.fillRect(
    image,
    x1: 436,
    y1: centerY - 18,
    x2: barEnd,
    y2: centerY + 18,
    radius: 18,
    color: checked ? _ink : _mutedInk,
  );

  if (checked) {
    _paintCheck(image, circleX, centerY);
  }
}

void _paintCheck(img.Image image, int centerX, int centerY) {
  final List<(double, double)> points = <(double, double)>[
    (centerX - 26.0, centerY + 1.0),
    (centerX - 6.0, centerY + 21.0),
    (centerX + 29.0, centerY - 20.0),
  ];
  const double halfWidth = 9.0;

  for (int index = 0; index < points.length - 1; index++) {
    final (double ax, double ay) = points[index];
    final (double bx, double by) = points[index + 1];
    final double dx = bx - ax;
    final double dy = by - ay;
    final double length = math.sqrt(dx * dx + dy * dy);
    final double nx = -dy / length * halfWidth;
    final double ny = dx / length * halfWidth;
    img.fillPolygon(
      image,
      vertices: <img.Point>[
        img.Point(ax + nx, ay + ny),
        img.Point(bx + nx, by + ny),
        img.Point(bx - nx, by - ny),
        img.Point(ax - nx, ay - ny),
      ],
      color: _card,
    );
  }
  for (final (double x, double y) in points) {
    img.fillCircle(
      image,
      x: x.round(),
      y: y.round(),
      radius: halfWidth.round(),
      color: _card,
      antialias: true,
    );
  }
}

int _stableHash(String value) {
  int hash = 0x811C9DC5;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}
