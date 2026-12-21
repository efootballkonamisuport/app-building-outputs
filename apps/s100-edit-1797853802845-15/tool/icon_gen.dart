import 'dart:io';

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 15';
  final style = args.length > 1 ? args[1] : 'modern';
  final palette = _Palette.forStyle(style);

  final icon = img.Image(width: 1024, height: 1024, numChannels: 4);
  _paintBackground(icon, palette);
  _paintChecklist(icon, palette, scale: 0.90, withShadow: true);

  final foreground = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _paintChecklist(foreground, palette, scale: 0.74, withShadow: false);

  final directory = Directory('assets/icon');
  directory.createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Wrote launcher icons for "$name" using the $style style.');
}

void _paintBackground(img.Image image, _Palette palette) {
  for (var y = 0; y < image.height; y++) {
    final t = y / (image.height - 1);
    final color = _mix(palette.backgroundTop, palette.backgroundBottom, t);
    img.fillRect(image, x1: 0, y1: y, x2: image.width - 1, y2: y, color: color);
  }

  img.fillCircle(
    image,
    x: 860,
    y: 150,
    radius: 280,
    color: _withAlpha(palette.accent, 0.16),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 150,
    y: 900,
    radius: 250,
    color: _withAlpha(palette.accent2, 0.14),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 920,
    y: 760,
    radius: 150,
    color: _withAlpha(palette.cream, 0.06),
    antialias: true,
  );
}

void _paintChecklist(
  img.Image image,
  _Palette palette, {
  required double scale,
  required bool withShadow,
}) {
  const baseWidth = 560.0;
  const baseHeight = 620.0;
  final cardWidth = baseWidth * scale;
  final cardHeight = baseHeight * scale;
  final left = 512 - cardWidth / 2;
  final top = 512 - cardHeight / 2;

  int x(num value) => (left + value * scale).round();
  int y(num value) => (top + value * scale).round();
  int d(num value) => (value * scale).round();

  if (withShadow) {
    img.fillRect(
      image,
      x1: x(18),
      y1: y(28),
      x2: x(baseWidth + 14),
      y2: y(baseHeight + 20),
      radius: d(104),
      color: img.ColorRgba8(0, 28, 25, 82),
    );
  }

  img.fillRect(
    image,
    x1: x(0),
    y1: y(0),
    x2: x(baseWidth),
    y2: y(baseHeight),
    radius: d(96),
    color: palette.card,
  );

  img.fillCircle(
    image,
    x: x(110),
    y: y(112),
    radius: d(42),
    color: palette.accent2,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x(110),
    y: y(112),
    radius: d(20),
    color: palette.cream,
    antialias: true,
  );

  img.fillRect(
    image,
    x1: x(176),
    y1: y(88),
    x2: x(432),
    y2: y(114),
    radius: d(13),
    color: _withAlpha(palette.ink, 0.22),
  );
  img.fillRect(
    image,
    x1: x(176),
    y1: y(130),
    x2: x(350),
    y2: y(150),
    radius: d(10),
    color: _withAlpha(palette.ink, 0.13),
  );
  img.fillCircle(
    image,
    x: x(470),
    y: y(112),
    radius: d(14),
    color: palette.accent,
    antialias: true,
  );

  img.fillRect(
    image,
    x1: x(60),
    y1: y(190),
    x2: x(500),
    y2: y(194),
    radius: d(2),
    color: _withAlpha(palette.ink, 0.10),
  );

  final rows = <int>[258, 360, 462];
  for (var index = 0; index < rows.length; index++) {
    final centerY = rows[index];
    final checked = index < 2;
    if (checked) {
      img.fillCircle(
        image,
        x: x(110),
        y: y(centerY),
        radius: d(38),
        color: palette.accent,
        antialias: true,
      );
      _drawCheck(
        image,
        centerX: x(110),
        centerY: y(centerY),
        size: d(42),
        color: palette.cream,
        thickness: d(9),
      );
    } else {
      img.fillCircle(
        image,
        x: x(110),
        y: y(centerY),
        radius: d(38),
        color: _withAlpha(palette.ink, 0.12),
        antialias: true,
      );
      img.fillCircle(
        image,
        x: x(110),
        y: y(centerY),
        radius: d(29),
        color: palette.card,
        antialias: true,
      );
    }

    img.fillRect(
      image,
      x1: x(176),
      y1: y(centerY - 12),
      x2: x(
        index == 0
            ? 474
            : index == 1
            ? 430
            : 386,
      ),
      y2: y(centerY + 12),
      radius: d(12),
      color: _withAlpha(palette.ink, checked ? 0.70 : 0.20),
    );
  }

  img.fillCircle(
    image,
    x: x(488),
    y: y(556),
    radius: d(66),
    color: palette.backgroundBottom,
    antialias: true,
  );
  _drawCheck(
    image,
    centerX: x(488),
    centerY: y(556),
    size: d(66),
    color: palette.cream,
    thickness: d(14),
  );
}

void _drawCheck(
  img.Image image, {
  required int centerX,
  required int centerY,
  required int size,
  required img.Color color,
  required int thickness,
}) {
  final startX = centerX - (size * 0.42).round();
  final startY = centerY + (size * 0.02).round();
  final cornerX = centerX - (size * 0.08).round();
  final cornerY = centerY + (size * 0.34).round();
  final endX = centerX + (size * 0.48).round();
  final endY = centerY - (size * 0.32).round();

  img.drawLine(
    image,
    x1: startX,
    y1: startY,
    x2: cornerX,
    y2: cornerY,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: cornerX,
    y1: cornerY,
    x2: endX,
    y2: endY,
    color: color,
    thickness: thickness,
    antialias: true,
  );
}

img.Color _mix(img.Color a, img.Color b, double t) {
  return img.ColorRgba8(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
    (a.a + (b.a - a.a) * t).round(),
  );
}

img.Color _withAlpha(img.Color color, double alpha) {
  return img.ColorRgba8(
    color.r.round(),
    color.g.round(),
    color.b.round(),
    (255 * alpha).round(),
  );
}

class _Palette {
  const _Palette({
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.card,
    required this.ink,
    required this.accent,
    required this.accent2,
    required this.cream,
  });

  final img.Color backgroundTop;
  final img.Color backgroundBottom;
  final img.Color card;
  final img.Color ink;
  final img.Color accent;
  final img.Color accent2;
  final img.Color cream;

  static _Palette forStyle(String style) {
    final normalized = style.toLowerCase();
    if (normalized.contains('warm') || normalized.contains('playful')) {
      return _Palette(
        backgroundTop: img.ColorRgba8(0x3D, 0x24, 0x1E, 0xFF),
        backgroundBottom: img.ColorRgba8(0x8A, 0x4E, 0x2E, 0xFF),
        card: img.ColorRgba8(0xFF, 0xF3, 0xE5, 0xFF),
        ink: img.ColorRgba8(0x40, 0x27, 0x1C, 0xFF),
        accent: img.ColorRgba8(0xD9, 0x6A, 0x39, 0xFF),
        accent2: img.ColorRgba8(0xF4, 0xC2, 0x63, 0xFF),
        cream: img.ColorRgba8(0xFF, 0xFC, 0xF7, 0xFF),
      );
    }
    if (normalized.contains('cool') || normalized.contains('calm')) {
      return _Palette(
        backgroundTop: img.ColorRgba8(0x16, 0x28, 0x3C, 0xFF),
        backgroundBottom: img.ColorRgba8(0x2D, 0x55, 0x7A, 0xFF),
        card: img.ColorRgba8(0xEB, 0xF4, 0xFF, 0xFF),
        ink: img.ColorRgba8(0x1A, 0x30, 0x47, 0xFF),
        accent: img.ColorRgba8(0x3D, 0x7C, 0xC4, 0xFF),
        accent2: img.ColorRgba8(0x8F, 0xD0, 0xE8, 0xFF),
        cream: img.ColorRgba8(0xF8, 0xFC, 0xFF, 0xFF),
      );
    }
    return _Palette(
      backgroundTop: img.ColorRgba8(0x06, 0x3D, 0x38, 0xFF),
      backgroundBottom: img.ColorRgba8(0x0B, 0x6B, 0x60, 0xFF),
      card: img.ColorRgba8(0xEA, 0xF8, 0xF3, 0xFF),
      ink: img.ColorRgba8(0x0B, 0x3B, 0x36, 0xFF),
      accent: img.ColorRgba8(0x12, 0xA5, 0x94, 0xFF),
      accent2: img.ColorRgba8(0xF2, 0xB4, 0x5A, 0xFF),
      cream: img.ColorRgba8(0xFF, 0xFD, 0xF8, 0xFF),
    );
  }
}
