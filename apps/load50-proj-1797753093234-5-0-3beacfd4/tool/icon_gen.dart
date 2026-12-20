import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const int _center = _size ~/ 2;

class _Palette {
  _Palette({
    required this.top,
    required this.bottom,
    required this.cream,
    required this.track,
    required this.accent,
  });

  final img.Color top;
  final img.Color bottom;
  final img.Color cream;
  final img.Color track;
  final img.Color accent;
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load 5-0';
  final String style = args.length > 1 ? args[1] : 'modern';
  final _Palette palette = _paletteFor(name, style);

  final img.Image background = _renderBackground(palette);
  final img.Image foreground = _renderForeground(palette);

  Directory('assets/icon').createSync(recursive: true);
  File('assets/icon/app_icon.png')
      .writeAsBytesSync(img.encodePng(background, level: 9));
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 9));
}

_Palette _paletteFor(String name, String style) {
  final String seed = '$name|$style'.toLowerCase();
  int hash = 7;
  for (final int unit in seed.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }

  final List<img.Color> accents = <img.Color>[
    img.ColorRgb8(242, 183, 5),
    img.ColorRgb8(255, 143, 107),
    img.ColorRgb8(143, 227, 192),
    img.ColorRgb8(124, 196, 255),
  ];

  return _Palette(
    top: img.ColorRgb8(23, 78, 67),
    bottom: img.ColorRgb8(8, 36, 31),
    cream: img.ColorRgb8(247, 242, 228),
    track: img.ColorRgba8(247, 242, 228, 48),
    accent: accents[hash % accents.length],
  );
}

img.Image _renderBackground(_Palette palette) {
  final img.Image canvas = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );

  for (int y = 0; y < _size; y++) {
    final double t = y / (_size - 1);
    final img.Color color = img.ColorRgba8(
      (palette.top.r + (palette.bottom.r - palette.top.r) * t).round(),
      (palette.top.g + (palette.bottom.g - palette.top.g) * t).round(),
      (palette.top.b + (palette.bottom.b - palette.top.b) * t).round(),
      255,
    );
    img.drawLine(
      canvas,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: color,
    );
  }

  img.fillCircle(
    canvas,
    x: _center,
    y: _center - 30,
    radius: 372,
    color: img.ColorRgba8(255, 255, 255, 14),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: _center,
    y: _center - 30,
    radius: 268,
    color: img.ColorRgba8(255, 255, 255, 12),
    antialias: true,
  );

  _drawSymbol(canvas, palette);
  return canvas;
}

img.Image _renderForeground(_Palette palette) {
  final img.Image canvas = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(canvas, palette);
  return canvas;
}

void _drawSymbol(img.Image canvas, _Palette palette) {
  const double radius = 258;
  const int bead = 25;
  const double segmentSpan = 52;
  const double segmentStep = 1.25;

  for (int segment = 0; segment < 5; segment++) {
    final double centerAngle = -90 + segment * 72;
    final bool filled = segment < 3;
    final img.Color color = filled ? palette.cream : palette.track;

    for (double angle = centerAngle - segmentSpan / 2;
        angle <= centerAngle + segmentSpan / 2;
        angle += segmentStep) {
      final double radians = angle * math.pi / 180;
      img.fillCircle(
        canvas,
        x: (_center + radius * math.cos(radians)).round(),
        y: (_center + radius * math.sin(radians)).round(),
        radius: bead,
        color: color,
        antialias: true,
      );
    }
  }

  final double accentAngle = (-90 + 2 * 72 + segmentSpan / 2) * math.pi / 180;
  img.fillCircle(
    canvas,
    x: (_center + radius * math.cos(accentAngle)).round(),
    y: (_center + radius * math.sin(accentAngle)).round(),
    radius: 34,
    color: palette.accent,
    antialias: true,
  );

  const int strokeRadius = 24;
  const List<(int, int)> checkPoints = <(int, int)>[
    (408, 520),
    (488, 600),
    (642, 428),
  ];

  for (int i = 0; i < checkPoints.length - 1; i++) {
    final (int x1, int y1) = checkPoints[i];
    final (int x2, int y2) = checkPoints[i + 1];
    _stampStroke(
      canvas,
      x1: x1,
      y1: y1,
      x2: x2,
      y2: y2,
      radius: strokeRadius,
      color: palette.cream,
    );
  }

  for (final (int x, int y) in checkPoints) {
    img.fillCircle(
      canvas,
      x: x,
      y: y,
      radius: strokeRadius,
      color: palette.cream,
      antialias: true,
    );
  }
}

void _stampStroke(
  img.Image canvas, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required int radius,
  required img.Color color,
}) {
  final double dx = (x2 - x1).toDouble();
  final double dy = (y2 - y1).toDouble();
  final double length = math.sqrt(dx * dx + dy * dy);
  final int steps = math.max(1, (length / 2).ceil());
  for (int i = 0; i <= steps; i++) {
    final double t = i / steps;
    img.fillCircle(
      canvas,
      x: (x1 + dx * t).round(),
      y: (y1 + dy * t).round(),
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}
