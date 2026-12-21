import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

class _Palette {
  const _Palette({
    required this.background,
    required this.backgroundAlt,
    required this.ringDim,
    required this.ringBright,
    required this.check,
  });

  final int background;
  final int backgroundAlt;
  final int ringDim;
  final int ringBright;
  final int check;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    background: 0xFF073B36,
    backgroundAlt: 0xFF0C534B,
    ringDim: 0xFF2C6F66,
    ringBright: 0xFF7DE2C3,
    check: 0xFFE8FFF8,
  ),
  _Palette(
    background: 0xFF1B1B4B,
    backgroundAlt: 0xFF292968,
    ringDim: 0xFF4A4A8F,
    ringBright: 0xFFB8C4FF,
    check: 0xFFF1F2FF,
  ),
  _Palette(
    background: 0xFF3E1738,
    backgroundAlt: 0xFF55224D,
    ringDim: 0xFF7A3A6F,
    ringBright: 0xFFF3A9DD,
    check: 0xFFFFF0FA,
  ),
  _Palette(
    background: 0xFF14351F,
    backgroundAlt: 0xFF1E4A2B,
    ringDim: 0xFF3C6B47,
    ringBright: 0xFFA9E7A0,
    check: 0xFFF2FFEF,
  ),
  _Palette(
    background: 0xFF102A43,
    backgroundAlt: 0xFF193C61,
    ringDim: 0xFF2E5A84,
    ringBright: 0xFF8ECDF7,
    check: 0xFFEFF9FF,
  ),
  _Palette(
    background: 0xFF43231A,
    backgroundAlt: 0xFF5C3023,
    ringDim: 0xFF8A4A38,
    ringBright: 0xFFFFC09E,
    check: 0xFFFFF5EF,
  ),
];

int _hash(String value) {
  var hash = 0x811C9DC5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

img.ColorRgba8 _color(int argb) {
  return img.ColorRgba8(
    (argb >> 16) & 0xFF,
    (argb >> 8) & 0xFF,
    argb & 0xFF,
    (argb >> 24) & 0xFF,
  );
}

void _strokeSegment(
  img.Image canvas, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required int radius,
  required img.Color color,
}) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final distance = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(1, (distance / (radius / 2)).ceil());
  for (var step = 0; step <= steps; step++) {
    final t = step / steps;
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

void _drawSymbol(
  img.Image canvas, {
  required int centerX,
  required int centerY,
  required int ringRadius,
  required int dotRadius,
  required int filledDots,
  required double checkScale,
  required _Palette palette,
  required bool withMedallion,
}) {
  const totalDots = 12;
  final dim = _color(palette.ringDim);
  final bright = _color(palette.ringBright);
  final check = _color(palette.check);

  for (var index = 0; index < totalDots; index++) {
    final angle = -math.pi / 2 + (2 * math.pi * index) / totalDots;
    final x = (centerX + math.cos(angle) * ringRadius).round();
    final y = (centerY + math.sin(angle) * ringRadius).round();
    img.fillCircle(
      canvas,
      x: x,
      y: y,
      radius: dotRadius,
      color: index < filledDots ? bright : dim,
      antialias: true,
    );
  }

  if (withMedallion) {
    img.fillCircle(
      canvas,
      x: centerX,
      y: centerY,
      radius: (226 * checkScale).round(),
      color: _color(palette.background),
      antialias: true,
    );
  }

  final startX = (centerX - 146 * checkScale).round();
  final startY = (centerY + 8 * checkScale).round();
  final midX = (centerX - 44 * checkScale).round();
  final midY = (centerY + 110 * checkScale).round();
  final endX = (centerX + 156 * checkScale).round();
  final endY = (centerY - 102 * checkScale).round();
  final thickness = (64 * checkScale).round();
  final capRadius = (thickness / 2).round();

  _strokeSegment(
    canvas,
    x1: startX,
    y1: startY,
    x2: midX,
    y2: midY,
    radius: capRadius,
    color: check,
  );
  _strokeSegment(
    canvas,
    x1: midX,
    y1: midY,
    x2: endX,
    y2: endY,
    radius: capRadius,
    color: check,
  );
}

void main(List<String> args) {
  final displayName = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Stress 49';
  final style = args.length > 1 && args[1].trim().isNotEmpty
      ? args[1].trim()
      : 'modern';
  final hash = _hash('$displayName|$style');
  final palette = _palettes[hash % _palettes.length];
  final filledDots = 8 + (hash >> 8) % 4;

  final icon = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(icon, color: _color(palette.background));
  img.fillCircle(
    icon,
    x: 880,
    y: 140,
    radius: 330,
    color: _color(palette.backgroundAlt),
    antialias: true,
  );
  img.fillCircle(
    icon,
    x: 130,
    y: 930,
    radius: 280,
    color: _color(palette.backgroundAlt),
    antialias: true,
  );
  _drawSymbol(
    icon,
    centerX: 512,
    centerY: 512,
    ringRadius: 286,
    dotRadius: 30,
    filledDots: filledDots,
    checkScale: 1,
    palette: palette,
    withMedallion: true,
  );

  final foreground = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(
    foreground,
    centerX: 512,
    centerY: 512,
    ringRadius: 272,
    dotRadius: 30,
    filledDots: filledDots,
    checkScale: 0.92,
    palette: palette,
    withMedallion: true,
  );

  final directory = Directory('assets/icon');
  directory.createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated $displayName icon ($style) with ${filledDots} progress dots.',
  );
}
