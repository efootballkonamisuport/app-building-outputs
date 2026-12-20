import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Load 49-0';
  final style = args.length > 1 ? args[1] : 'Modern';
  final seed = _stableHash('$name|$style');
  final palette = _paletteFor(style);

  Directory('assets/icon').createSync(recursive: true);
  final icon = _render(palette, seed, foreground: false);
  final foreground = _render(palette, seed, foreground: true);
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File(
    'assets/icon/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));
}

class _Palette {
  const _Palette({
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.ring,
    required this.accent,
    required this.badge,
    required this.track,
  });

  final int backgroundTop;
  final int backgroundBottom;
  final int ring;
  final int accent;
  final int badge;
  final int track;
}

_Palette _paletteFor(String style) {
  final key = style.toLowerCase();
  if (key.contains('calm') ||
      key.contains('serene') ||
      key.contains('minimal')) {
    return const _Palette(
      backgroundTop: 0xFF155E75,
      backgroundBottom: 0xFF083344,
      ring: 0xFFE8FBFF,
      accent: 0xFFB2EBF2,
      badge: 0xFF0B4B5C,
      track: 0xFF226E7E,
    );
  }
  if (key.contains('warm') ||
      key.contains('playful') ||
      key.contains('sun')) {
    return const _Palette(
      backgroundTop: 0xFF8A4B1F,
      backgroundBottom: 0xFF4A2410,
      ring: 0xFFFFF5E8,
      accent: 0xFFFFD59A,
      badge: 0xFF6B3410,
      track: 0xFFA56636,
    );
  }
  if (key.contains('bold') ||
      key.contains('vibrant') ||
      key.contains('purple')) {
    return const _Palette(
      backgroundTop: 0xFF4F378B,
      backgroundBottom: 0xFF2B1B52,
      ring: 0xFFF7F0FF,
      accent: 0xFFE7C6FF,
      badge: 0xFF3B2670,
      track: 0xFF6A54A3,
    );
  }
  return const _Palette(
    backgroundTop: 0xFF0A6B63,
    backgroundBottom: 0xFF003733,
    ring: 0xFFF2FFFC,
    accent: 0xFFB9F5D8,
    badge: 0xFF004D47,
    track: 0xFF2B7F76,
  );
}

img.Image _render(_Palette palette, int seed, {required bool foreground}) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  image.clear(img.ColorRgba8(0, 0, 0, 0));

  final center = _size / 2;
  if (foreground) {
    img.fillCircle(
      image,
      x: center.round(),
      y: center.round(),
      radius: 318,
      color: _rgb(palette.badge),
      antialias: true,
    );
    img.fillCircle(
      image,
      x: 420,
      y: 404,
      radius: 176,
      color: _rgba(0xFFFFFF, 18),
      antialias: true,
    );
  } else {
    for (var y = 0; y < _size; y += 1) {
      final color = _lerp(
        palette.backgroundTop,
        palette.backgroundBottom,
        y / (_size - 1),
      );
      for (var x = 0; x < _size; x += 1) {
        image.setPixelRgba(x, y, color.$1, color.$2, color.$3, 255);
      }
    }
    final blobX = 710 + seed % 210;
    final blobY = 80 + (seed >> 8) % 220;
    img.fillCircle(
      image,
      x: blobX,
      y: blobY,
      radius: 250,
      color: _rgba(0x8FE3D7, 34),
      antialias: true,
    );
    img.fillCircle(
      image,
      x: 120 + (seed >> 4) % 160,
      y: 860 + (seed >> 12) % 120,
      radius: 280,
      color: _rgba(0x001E1B, 52),
      antialias: true,
    );
  }

  final ringRadius = foreground ? 244.0 : 300.0;
  final ringWidth = foreground ? 52.0 : 58.0;
  final checkWidth = foreground ? 54.0 : 66.0;
  final checkScale = ringRadius / 300.0;
  final start = -math.pi / 2;
  final sweep = math.pi * 1.55;

  _drawArc(
    image,
    centerX: center,
    centerY: center,
    radius: ringRadius,
    thickness: ringWidth,
    start: start,
    sweep: math.pi * 2,
    color: _rgb(palette.track),
  );
  _drawArc(
    image,
    centerX: center,
    centerY: center,
    radius: ringRadius,
    thickness: ringWidth,
    start: start,
    sweep: sweep,
    color: _rgb(palette.ring),
  );

  final p1 = Offset(center - 110 * checkScale, center + 8 * checkScale);
  final p2 = Offset(center - 26 * checkScale, center + 92 * checkScale);
  final p3 = Offset(center + 136 * checkScale, center - 84 * checkScale);
  final checkColor = _rgb(palette.accent);
  _thickLine(image, p1, p2, checkWidth, checkColor);
  _thickLine(image, p2, p3, checkWidth, checkColor);

  return image;
}

class Offset {
  const Offset(this.x, this.y);

  final double x;
  final double y;
}

void _drawArc(
  img.Image image, {
  required double centerX,
  required double centerY,
  required double radius,
  required double thickness,
  required double start,
  required double sweep,
  required img.Color color,
}) {
  final steps = math.max(
    24,
    (radius * sweep.abs() / (thickness * 0.2)).ceil(),
  );
  final stamp = (thickness / 2).round();
  for (var i = 0; i <= steps; i += 1) {
    final angle = start + sweep * i / steps;
    final x = (centerX + math.cos(angle) * radius).round();
    final y = (centerY + math.sin(angle) * radius).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: stamp,
      color: color,
      antialias: true,
    );
  }
}

void _thickLine(
  img.Image image,
  Offset start,
  Offset end,
  double width,
  img.Color color,
) {
  final dx = end.x - start.x;
  final dy = end.y - start.y;
  final distance = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(2, (distance / (width * 0.18)).ceil());
  final stamp = (width / 2).round();
  for (var i = 0; i <= steps; i += 1) {
    final t = i / steps;
    img.fillCircle(
      image,
      x: (start.x + dx * t).round(),
      y: (start.y + dy * t).round(),
      radius: stamp,
      color: color,
      antialias: true,
    );
  }
}

img.Color _rgb(int hex) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    255,
  );
}

img.Color _rgba(int hex, int alpha) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}

(int, int, int) _lerp(int start, int end, double t) {
  final r = ((start >> 16 & 0xFF) * (1 - t) + (end >> 16 & 0xFF) * t).round();
  final g = ((start >> 8 & 0xFF) * (1 - t) + (end >> 8 & 0xFF) * t).round();
  final b = ((start & 0xFF) * (1 - t) + (end & 0xFF) * t).round();
  return (r, g, b);
}

int _stableHash(String value) {
  var hash = 0x811C9DC5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}
