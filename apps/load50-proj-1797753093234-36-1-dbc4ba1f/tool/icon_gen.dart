import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvas = 1024;

final List<img.ColorRgba8> _sparkPalette = <img.ColorRgba8>[
  img.ColorRgba8(255, 193, 94, 255),
  img.ColorRgba8(255, 173, 90, 255),
  img.ColorRgba8(246, 200, 95, 255),
];

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Load 36-1';
  final style = args.length > 1 ? args[1] : 'Modern (Material 3)';
  final variant = _stableHash('$name|$style');
  final sparkColor = _sparkPalette[variant % _sparkPalette.length];

  final opaque = _drawBackground(variant);
  final foreground = _drawForeground(sparkColor);

  img.compositeImage(opaque, foreground);

  final outputDir = Directory('assets/icon');
  if (!outputDir.existsSync()) {
    outputDir.createSync(recursive: true);
  }
  File('${outputDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(opaque));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout
      .writeln('Generated launcher icons for "$name" in "${outputDir.path}".');
}

int _stableHash(String value) {
  var hash = 0x811c9dc5;
  for (final code in value.codeUnits) {
    hash ^= code;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

img.Image _drawBackground(int variant) {
  final image = img.Image(width: _canvas, height: _canvas, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(10, 74, 56, 255));

  img.fillCircle(
    image,
    x: 130,
    y: 90,
    radius: 610,
    color: img.ColorRgba8(17, 107, 82, 255),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 1050,
    y: 1040,
    radius: 650,
    color: img.ColorRgba8(6, 48, 37, 255),
    antialias: true,
  );
  final shift = ((variant % 3) - 1) * 26;
  img.fillCircle(
    image,
    x: 830 + shift,
    y: 170,
    radius: 250,
    color: img.ColorRgba8(14, 89, 68, 255),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 86,
    y: 980,
    radius: 280,
    color: img.ColorRgba8(6, 43, 33, 255),
    antialias: true,
  );

  return image;
}

img.Image _drawForeground(img.ColorRgba8 sparkColor) {
  final image = img.Image(width: _canvas, height: _canvas, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));

  final cream = img.ColorRgba8(247, 245, 234, 255);
  final pine = img.ColorRgba8(29, 104, 79, 255);
  final softBar = img.ColorRgba8(184, 207, 195, 255);
  final pendingRing = img.ColorRgba8(148, 177, 163, 255);
  final white = img.ColorRgba8(255, 255, 255, 255);
  final shadow = img.ColorRgba8(2, 28, 20, 100);

  img.fillRect(
    image,
    x1: 326,
    y1: 286,
    x2: 725,
    y2: 773,
    radius: 112,
    color: shadow,
  );
  img.fillRect(
    image,
    x1: 312,
    y1: 268,
    x2: 711,
    y2: 755,
    radius: 112,
    color: cream,
  );

  const rowOne = 388;
  const rowTwo = 512;
  const rowThree = 636;
  const circleX = 402;

  img.fillCircle(
    image,
    x: circleX,
    y: rowOne,
    radius: 40,
    color: pine,
    antialias: true,
  );
  _drawCheck(image, circleX, rowOne, white);
  _drawPill(image, 470, rowOne, 650, pine);

  img.fillCircle(
    image,
    x: circleX,
    y: rowTwo,
    radius: 40,
    color: pine,
    antialias: true,
  );
  _drawCheck(image, circleX, rowTwo, white);
  _drawPill(image, 470, rowTwo, 624, pine);

  img.fillCircle(
    image,
    x: circleX,
    y: rowThree,
    radius: 40,
    color: pendingRing,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: circleX,
    y: rowThree,
    radius: 24,
    color: cream,
    antialias: true,
  );
  _drawPill(image, 470, rowThree, 598, softBar);

  _drawSpark(
    image,
    cx: 719,
    cy: 293,
    outer: 56,
    inner: 18,
    color: sparkColor,
  );

  return image;
}

void _drawPill(
    img.Image image, int left, int centerY, int right, img.Color color) {
  const thickness = 36;
  img.drawLine(
    image,
    x1: left,
    y1: centerY,
    x2: right,
    y2: centerY,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: left,
    y: centerY,
    radius: thickness ~/ 2,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: right,
    y: centerY,
    radius: thickness ~/ 2,
    color: color,
    antialias: true,
  );
}

void _drawCheck(img.Image image, int cx, int cy, img.Color color) {
  const thickness = 13;
  img.drawLine(
    image,
    x1: cx - 18,
    y1: cy + 1,
    x2: cx - 6,
    y2: cy + 13,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: cx - 6,
    y1: cy + 13,
    x2: cx + 19,
    y2: cy - 12,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  for (final point in <List<int>>[
    <int>[cx - 18, cy + 1],
    <int>[cx - 6, cy + 13],
    <int>[cx + 19, cy - 12],
  ]) {
    img.fillCircle(
      image,
      x: point[0],
      y: point[1],
      radius: 6,
      color: color,
      antialias: true,
    );
  }
}

void _drawSpark(
  img.Image image, {
  required int cx,
  required int cy,
  required int outer,
  required int inner,
  required img.Color color,
}) {
  final vertices = <img.Point>[];
  for (var index = 0; index < 8; index++) {
    final angle = -math.pi / 2 + index * math.pi / 4;
    final radius = index.isEven ? outer : inner;
    vertices.add(
      img.Point(
        cx + math.cos(angle) * radius,
        cy + math.sin(angle) * radius,
      ),
    );
  }
  img.fillPolygon(image, vertices: vertices, color: color);
  for (var index = 0; index < 8; index += 2) {
    img.fillCircle(
      image,
      x: vertices[index].xi,
      y: vertices[index].yi,
      radius: 7,
      color: color,
      antialias: true,
    );
  }
}
