import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _outputSize = 1024;
const int _supersample = 2;
const int _workingSize = _outputSize * _supersample;

const int _pine = 0x0E5C50;
const int _pineLight = 0x14695C;
const int _pineDark = 0x0A4B41;
const int _paper = 0xFFFFFCF6;

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Study Notes';
  final style = args.length > 1 ? args[1].trim() : '';
  final accent = _accentFor(style);

  final icon = _render(accent: accent, withBackground: true, symbolScale: 0.96);
  final foreground =
      _render(accent: accent, withBackground: false, symbolScale: 0.86);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for "$name" (style: '
      '${style.isEmpty ? 'default' : style}).');
}

int _accentFor(String style) {
  final value = style.toLowerCase();
  if (value.contains('expressive') ||
      value.contains('playful') ||
      value.contains('game')) {
    return 0xFFF79A63;
  }
  if (value.contains('trust') || value.contains('finance')) {
    return 0xFFE9C37D;
  }
  if (value.contains('health')) {
    return 0xFFF3B7A4;
  }
  if (value.contains('commerce')) {
    return 0xFFFFB454;
  }
  return 0xFFF2AD66;
}

img.Image _render({
  required int accent,
  required bool withBackground,
  required double symbolScale,
}) {
  final canvas = img.Image(
    width: _workingSize,
    height: _workingSize,
    numChannels: 4,
  );

  if (withBackground) {
    img.fill(canvas, color: _color(_pine));
    img.fillCircle(
      canvas,
      x: _px(826),
      y: _px(196),
      radius: _px(300),
      color: _color(_pineLight),
      antialias: true,
    );
    img.fillCircle(
      canvas,
      x: _px(168),
      y: _px(900),
      radius: _px(286),
      color: _color(_pineDark),
      antialias: true,
    );
  } else {
    img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));
  }

  final painter = _SymbolPainter(
    canvas: canvas,
    scale: symbolScale,
    accent: accent,
  );

  painter.paintPage();
  painter.paintBinding();
  painter.paintLines();
  painter.paintStar();

  return img.copyResize(
    canvas,
    width: _outputSize,
    height: _outputSize,
    interpolation: img.Interpolation.cubic,
  );
}

img.Color _color(int rgb, {int alpha = 255}) {
  return img.ColorRgba8(
    (rgb >> 16) & 0xFF,
    (rgb >> 8) & 0xFF,
    rgb & 0xFF,
    alpha,
  );
}

int _px(num value) => (value * _supersample).round();

class _SymbolPainter {
  _SymbolPainter({
    required this.canvas,
    required this.scale,
    required this.accent,
  });

  final img.Image canvas;
  final double scale;
  final int accent;

  int x(num value) => _px(512 + (value - 512) * scale);
  int y(num value) => _px(512 + (value - 512) * scale);
  int size(num value) => _px(value * scale);

  void paintPage() {
    img.fillRect(
      canvas,
      x1: x(242),
      y1: y(268),
      x2: x(782),
      y2: y(828),
      radius: size(88),
      color: _color(_paper),
    );
  }

  void paintBinding() {
    for (final centerX in <int>[352, 512, 672]) {
      img.fillRect(
        canvas,
        x1: x(centerX - 23),
        y1: y(190),
        x2: x(centerX + 23),
        y2: y(302),
        radius: size(23),
        color: _color(accent),
      );
    }
  }

  void paintLines() {
    final lineColor = _color(_pine);
    img.fillRect(
      canvas,
      x1: x(326),
      y1: y(408),
      x2: x(698),
      y2: y(452),
      radius: size(22),
      color: lineColor,
    );
    img.fillRect(
      canvas,
      x1: x(326),
      y1: y(496),
      x2: x(698),
      y2: y(540),
      radius: size(22),
      color: lineColor,
    );
    img.fillRect(
      canvas,
      x1: x(326),
      y1: y(584),
      x2: x(590),
      y2: y(628),
      radius: size(22),
      color: lineColor,
    );
  }

  void paintStar() {
    const centerX = 646.0;
    const centerY = 704.0;
    const outerRadius = 70.0;
    const innerRadius = 32.0;
    final vertices = <img.Point>[];

    for (var i = 0; i < 10; i++) {
      final angle = -math.pi / 2 + i * math.pi / 5;
      final radius = i.isEven ? outerRadius : innerRadius;
      vertices.add(
        img.Point(
          x(centerX + math.cos(angle) * radius),
          y(centerY + math.sin(angle) * radius),
        ),
      );
    }

    img.fillPolygon(canvas, vertices: vertices, color: _color(accent));
  }
}
