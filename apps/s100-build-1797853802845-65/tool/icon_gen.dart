import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 65';
  final style = args.length > 1 ? args[1] : 'modern';

  final palette = _Palette.forSeed('$name|$style');

  final icon = _draw(palette, withBackground: true);
  final foreground = _draw(palette, withBackground: false);

  final directory = Directory('assets/icon');
  if (!directory.existsSync()) {
    directory.createSync(recursive: true);
  }

  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Wrote launcher icon for $name ($style).');
}

img.Image _draw(_Palette palette, {required bool withBackground}) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);

  if (withBackground) {
    _paintBackground(image, palette);
  } else {
    img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  }

  const centerX = _size ~/ 2;
  const centerY = _size ~/ 2;

  if (withBackground) {
    img.fillCircle(
      image,
      x: centerX,
      y: centerY - 24,
      radius: 404,
      color: img.ColorRgba8(
        palette.glow.r.toInt(),
        palette.glow.g.toInt(),
        palette.glow.b.toInt(),
        30,
      ),
      antialias: true,
    );
  }

  const ringRadius = 290.0;
  const stroke = 52.0;
  const startAngle = -math.pi / 2;
  const sweep = 300 * math.pi / 180;

  _stampArc(
    image,
    centerX: centerX.toDouble(),
    centerY: centerY.toDouble(),
    radius: ringRadius,
    startAngle: startAngle,
    sweep: sweep,
    stroke: stroke,
    color: palette.ring,
  );

  final endX = centerX + math.cos(startAngle + sweep) * ringRadius;
  final endY = centerY + math.sin(startAngle + sweep) * ringRadius;
  img.fillCircle(
    image,
    x: endX.round(),
    y: endY.round(),
    radius: 34,
    color: palette.accent,
    antialias: true,
  );

  _stampLine(
    image,
    img.Point(392, 524),
    img.Point(486, 620),
    stroke: 68,
    color: palette.check,
  );
  _stampLine(
    image,
    img.Point(486, 620),
    img.Point(648, 432),
    stroke: 68,
    color: palette.check,
  );

  return image;
}

void _paintBackground(img.Image image, _Palette palette) {
  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    final color = _mix(palette.top, palette.bottom, t);
    img.fillRect(image, x1: 0, y1: y, x2: _size - 1, y2: y, color: color);
  }
}

void _stampArc(
  img.Image image, {
  required double centerX,
  required double centerY,
  required double radius,
  required double startAngle,
  required double sweep,
  required double stroke,
  required img.Color color,
}) {
  final steps = (sweep * radius / (stroke * 0.28)).ceil();
  final radiusPx = (stroke / 2).round();
  for (var i = 0; i <= steps; i++) {
    final angle = startAngle + sweep * (i / steps);
    final x = centerX + math.cos(angle) * radius;
    final y = centerY + math.sin(angle) * radius;
    img.fillCircle(
      image,
      x: x.round(),
      y: y.round(),
      radius: radiusPx,
      color: color,
      antialias: true,
    );
  }
}

void _stampLine(
  img.Image image,
  img.Point from,
  img.Point to, {
  required double stroke,
  required img.Color color,
}) {
  final dx = (to.x - from.x).toDouble();
  final dy = (to.y - from.y).toDouble();
  final distance = math.sqrt(dx * dx + dy * dy);
  final steps = (distance / (stroke * 0.28)).ceil();
  final radiusPx = (stroke / 2).round();
  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    final x = from.x + dx * t;
    final y = from.y + dy * t;
    img.fillCircle(
      image,
      x: x.round(),
      y: y.round(),
      radius: radiusPx,
      color: color,
      antialias: true,
    );
  }
}

img.Color _mix(img.Color a, img.Color b, double t) {
  return img.ColorRgb8(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
  );
}

class _Palette {
  const _Palette({
    required this.top,
    required this.bottom,
    required this.glow,
    required this.ring,
    required this.check,
    required this.accent,
  });

  final img.Color top;
  final img.Color bottom;
  final img.Color glow;
  final img.Color ring;
  final img.Color check;
  final img.Color accent;

  static final List<_Palette> _options = <_Palette>[
    _Palette(
      top: img.ColorRgb8(10, 58, 51),
      bottom: img.ColorRgb8(47, 111, 98),
      glow: img.ColorRgb8(86, 168, 150),
      ring: img.ColorRgb8(244, 239, 226),
      check: img.ColorRgb8(244, 239, 226),
      accent: img.ColorRgb8(169, 214, 196),
    ),
    _Palette(
      top: img.ColorRgb8(12, 55, 40),
      bottom: img.ColorRgb8(46, 107, 79),
      glow: img.ColorRgb8(90, 156, 118),
      ring: img.ColorRgb8(242, 239, 227),
      check: img.ColorRgb8(242, 239, 227),
      accent: img.ColorRgb8(191, 222, 189),
    ),
    _Palette(
      top: img.ColorRgb8(8, 45, 51),
      bottom: img.ColorRgb8(23, 99, 106),
      glow: img.ColorRgb8(62, 148, 152),
      ring: img.ColorRgb8(239, 245, 242),
      check: img.ColorRgb8(239, 245, 242),
      accent: img.ColorRgb8(165, 220, 219),
    ),
  ];

  static _Palette forSeed(String seed) {
    var hash = 2166136261;
    for (final code in seed.codeUnits) {
      hash ^= code;
      hash = (hash * 16777619) & 0xFFFFFFFF;
    }
    return _options[hash % _options.length];
  }
}
