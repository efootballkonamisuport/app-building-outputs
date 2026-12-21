import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _baseSize = 1024;
const int _ss = 2;
const int _canvasSize = _baseSize * _ss;

const int _bgTop = 0x5566CC;
const int _bgBottom = 0x33409A;
const int _card = 0xF4F5FF;
const int _indigo = 0x4857B5;
const int _indigoSoft = 0x6B79CC;
const int _indigoMuted = 0xC3CBEF;
const int _indigoPale = 0xCBD2F0;
const int _indigoMist = 0xE9ECFB;
const int _mint = 0x9FE8B6;

img.ColorRgba8 _rgb(int hex, [int alpha = 255]) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}

int _px(num value) => (value * _ss).round();

void _roundedRect(
  img.Image canvas,
  num x1,
  num y1,
  num x2,
  num y2,
  num radius,
  img.Color color,
) {
  img.fillRect(
    canvas,
    x1: _px(x1),
    y1: _px(y1),
    x2: _px(x2),
    y2: _px(y2),
    radius: _px(radius),
    color: color,
  );
}

void _circle(img.Image canvas, num x, num y, num radius, img.Color color) {
  img.fillCircle(
    canvas,
    x: _px(x),
    y: _px(y),
    radius: _px(radius),
    color: color,
    antialias: true,
  );
}

void _segment(
  img.Image canvas,
  num ax,
  num ay,
  num bx,
  num by,
  num thickness,
  img.Color color,
) {
  final dx = bx - ax;
  final dy = by - ay;
  final length = math.sqrt(dx * dx + dy * dy);
  if (length == 0) return;
  final half = thickness / 2;
  final nx = -dy / length * half;
  final ny = dx / length * half;
  img.fillPolygon(
    canvas,
    vertices: [
      img.Point(_px(ax + nx), _px(ay + ny)),
      img.Point(_px(bx + nx), _px(by + ny)),
      img.Point(_px(bx - nx), _px(by - ny)),
      img.Point(_px(ax - nx), _px(ay - ny)),
    ],
    color: color,
  );
}

void _check(
  img.Image canvas,
  List<List<num>> points,
  num thickness,
  img.Color color,
) {
  for (var i = 0; i < points.length - 1; i++) {
    _segment(
      canvas,
      points[i][0],
      points[i][1],
      points[i + 1][0],
      points[i + 1][1],
      thickness,
      color,
    );
  }
  for (final point in points) {
    _circle(canvas, point[0], point[1], thickness / 2, color);
  }
}

int _seedFor(String name, String style) {
  var hash = 17;
  for (final unit in '$name|$style'.codeUnits) {
    hash = (hash * 31 + unit) & 0x7FFFFFFF;
  }
  return hash;
}

void _paintBackground(img.Image canvas, int seed) {
  final topR = (_bgTop >> 16) & 0xFF;
  final topG = (_bgTop >> 8) & 0xFF;
  final topB = _bgTop & 0xFF;
  final botR = (_bgBottom >> 16) & 0xFF;
  final botG = (_bgBottom >> 8) & 0xFF;
  final botB = _bgBottom & 0xFF;

  for (var y = 0; y < _canvasSize; y++) {
    final t = y / (_canvasSize - 1);
    final color = img.ColorRgba8(
      (topR + (botR - topR) * t).round(),
      (topG + (botG - topG) * t).round(),
      (topB + (botB - topB) * t).round(),
      255,
    );
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: _canvasSize - 1,
      y2: y,
      color: color,
    );
  }

  final shiftX = (seed % 33) - 16;
  final shiftY = ((seed >> 5) % 33) - 16;
  _circle(canvas, 866 + shiftX, 132 + shiftY, 264, _rgb(0xFFFFFF, 26));
  _circle(canvas, 92 + shiftY, 936 + shiftX, 246, _rgb(0x141E66, 72));
  _circle(canvas, 170 - shiftX, 160 - shiftY, 34, _rgb(_mint, 150));
  _circle(canvas, 880 - shiftY, 900 - shiftX, 52, _rgb(0xFFFFFF, 22));
}

void _paintChecklist(img.Image canvas) {
  _roundedRect(canvas, 232, 202, 792, 822, 104, _rgb(_card));

  const checkedRows = [332, 512];
  for (final y in checkedRows) {
    _roundedRect(canvas, 308, y - 56, 420, y + 56, 30, _rgb(_indigo));
    _check(
      canvas,
      [
        [338, y + 2],
        [357, y + 21],
        [391, y - 18],
      ],
      20,
      _rgb(0xFFFFFF),
    );
  }

  _roundedRect(canvas, 464, 332 - 26, 724, 332 + 26, 26, _rgb(_indigo));
  _roundedRect(canvas, 464, 512 - 26, 676, 512 + 26, 26, _rgb(_indigoSoft));

  _roundedRect(canvas, 308, 692 - 56, 420, 692 + 56, 30, _rgb(_indigoMuted));
  _roundedRect(canvas, 318, 692 - 46, 410, 692 + 46, 22, _rgb(_indigoMist));
  _roundedRect(canvas, 464, 692 - 26, 700, 692 + 26, 26, _rgb(_indigoPale));

  _circle(canvas, 748, 756, 88, _rgb(_card));
  _circle(canvas, 748, 756, 70, _rgb(_mint));
  _check(
    canvas,
    [
      [718, 758],
      [741, 781],
      [783, 732],
    ],
    22,
    _rgb(0xFFFFFF),
  );
}

img.Image _render({required bool opaque, required int seed}) {
  final canvas = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );

  if (opaque) {
    _paintBackground(canvas, seed);
  } else {
    img.fill(canvas, color: _rgb(_card, 0));
  }

  _paintChecklist(canvas);

  return img.copyResize(
    canvas,
    width: _baseSize,
    height: _baseSize,
    interpolation: img.Interpolation.average,
  );
}

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Stress 92';
  final style =
      args.length > 1 && args[1].trim().isNotEmpty ? args[1].trim() : 'modern';
  final seed = _seedFor(name, style);

  final outputDir = Directory('assets/icon')..createSync(recursive: true);

  final iconFile = File('${outputDir.path}/app_icon.png');
  iconFile.writeAsBytesSync(
    img.encodePng(_render(opaque: true, seed: seed)),
  );

  final foregroundFile = File('${outputDir.path}/app_icon_foreground.png');
  foregroundFile.writeAsBytesSync(
    img.encodePng(_render(opaque: false, seed: seed)),
  );

  stdout.writeln(
    'Generated $name ($style) launcher icons: ${iconFile.path}, ${foregroundFile.path}',
  );
}
