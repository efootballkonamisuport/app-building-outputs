import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const int _scale = 3;
const int _canvas = _size * _scale;
const int _center = _canvas ~/ 2;

final img.Color _deep = img.ColorRgba8(0x22, 0x25, 0x5E, 255);
final img.Color _deepSoft = img.ColorRgba8(0x28, 0x2B, 0x6E, 255);
final img.Color _deepLift = img.ColorRgba8(0x2C, 0x30, 0x78, 255);
final img.Color _ring = img.ColorRgba8(0x7C, 0x88, 0xF2, 255);
final img.Color _inner = img.ColorRgba8(0x34, 0x3A, 0x98, 255);
final img.Color _primary = img.ColorRgba8(0x4F, 0x5B, 0xD5, 255);
final img.Color _white = img.ColorRgba8(0xFF, 0xFF, 0xFF, 255);
final img.Color _clear = img.ColorRgba8(0, 0, 0, 0);

final List<img.Color> _accents = [
  img.ColorRgba8(0xFF, 0xD1, 0x66, 255),
  img.ColorRgba8(0x6B, 0xE5, 0xC8, 255),
  img.ColorRgba8(0xFF, 0x9E, 0xC7, 255),
];

int _s(num value) => (value * _scale).round();

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Load 38-0';
  final style = args.length > 1 ? args[1] : 'modern';
  final accent = _accentFor(style);

  final icon = _render(onBackground: true, accent: accent);
  final foreground = _render(onBackground: false, accent: accent);

  final directory = Directory('assets/icon');
  if (!directory.existsSync()) {
    directory.createSync(recursive: true);
  }

  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icon for $name ($style).');
}

img.Color _accentFor(String style) {
  var hash = 0;
  for (final unit in style.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return _accents[hash % _accents.length];
}

img.Image _render({required bool onBackground, required img.Color accent}) {
  final canvas = img.Image(width: _canvas, height: _canvas, numChannels: 4);
  img.fill(canvas, color: onBackground ? _deep : _clear);

  if (onBackground) {
    img.fillCircle(canvas, x: _center, y: _center, radius: _s(500), color: _deepSoft);
    img.fillCircle(canvas, x: _center, y: _center, radius: _s(440), color: _deepLift);
  }

  final outerRadius = _s(onBackground ? 340 : 316);
  final innerRadius = _s(onBackground ? 296 : 274);

  img.fillCircle(canvas, x: _center, y: _center, radius: outerRadius, color: _ring);
  img.fillCircle(
    canvas,
    x: _center,
    y: _center,
    radius: innerRadius,
    color: onBackground ? _inner : _primary,
  );

  final stroke = _s(onBackground ? 86 : 80);
  final start = img.Point(_center - _s(148), _center + _s(4));
  final corner = img.Point(_center - _s(42), _center + _s(110));
  final finish = img.Point(_center + _s(168), _center - _s(122));

  _thickLine(canvas, start, corner, stroke, _white);
  _thickLine(canvas, corner, finish, stroke, _white);

  img.fillCircle(
    canvas,
    x: _center - _s(180),
    y: _center - _s(170),
    radius: _s(20),
    color: accent,
  );

  if (onBackground) {
    img.fillCircle(
      canvas,
      x: _center - _s(336),
      y: _center + _s(286),
      radius: _s(18),
      color: accent,
    );
    img.fillCircle(
      canvas,
      x: _center + _s(322),
      y: _center + _s(236),
      radius: _s(12),
      color: _ring,
    );
  }

  return _downsample(canvas);
}

void _thickLine(
  img.Image canvas,
  img.Point a,
  img.Point b,
  int width,
  img.Color color,
) {
  final radius = width ~/ 2;
  final dx = b.x - a.x;
  final dy = b.y - a.y;
  final distance = math.sqrt(dx * dx + dy * dy);
  final step = math.max(1.0, radius * 0.2);
  final steps = (distance / step).ceil();

  for (var index = 0; index <= steps; index++) {
    final t = steps == 0 ? 0.0 : index / steps;
    final x = (a.x + dx * t).round();
    final y = (a.y + dy * t).round();
    img.fillCircle(canvas, x: x, y: y, radius: radius, color: color);
  }
}

img.Image _downsample(img.Image source) {
  final output = img.Image(width: _size, height: _size, numChannels: 4);
  const samples = _scale * _scale;

  for (var y = 0; y < _size; y++) {
    for (var x = 0; x < _size; x++) {
      var r = 0;
      var g = 0;
      var b = 0;
      var a = 0;
      for (var dy = 0; dy < _scale; dy++) {
        final sy = y * _scale + dy;
        for (var dx = 0; dx < _scale; dx++) {
          final pixel = source.getPixel(x * _scale + dx, sy);
          final alpha = pixel.a.toInt();
          r += pixel.r.toInt() * alpha;
          g += pixel.g.toInt() * alpha;
          b += pixel.b.toInt() * alpha;
          a += alpha;
        }
      }
      if (a == 0) {
        output.setPixelRgba(x, y, 0, 0, 0, 0);
      } else {
        output.setPixelRgba(
          x,
          y,
          (r / a).round(),
          (g / a).round(),
          (b / a).round(),
          (a / samples).round(),
        );
      }
    }
  }
  return output;
}
