import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

img.ColorRgba8 _rgba(int r, int g, int b, [int a = 255]) =>
    img.ColorRgba8(r, g, b, a);

img.ColorRgba8 _hex(int value, [int alpha = 255]) => img.ColorRgba8(
  (value >> 16) & 0xFF,
  (value >> 8) & 0xFF,
  value & 0xFF,
  alpha,
);

class _Palette {
  _Palette({
    required this.top,
    required this.bottom,
    required this.accent,
    required this.glow,
    required this.checkOnAccent,
    required this.glowTwo,
  });

  final img.ColorRgba8 top;
  final img.ColorRgba8 bottom;
  final img.ColorRgba8 accent;
  final img.ColorRgba8 glow;
  final img.ColorRgba8 glowTwo;
  final img.ColorRgba8 checkOnAccent;

  factory _Palette.forStyle(String style) {
    final lower = style.toLowerCase();
    final cool = lower.contains('cool') || lower.contains('ocean');
    final bold =
        lower.contains('bold') ||
        lower.contains('vibrant') ||
        lower.contains('expressive');
    final calm = lower.contains('calm') || lower.contains('soft');

    final top = cool ? _hex(0xFF0E4254) : _hex(0xFF0F4034);
    final bottom = cool ? _hex(0xFF24788C) : _hex(0xFF2E7D5B);
    final accent = bold
        ? _hex(0xFFFF8A65)
        : calm
        ? _hex(0xFF8FD3A8)
        : _hex(0xFFF2B84B);
    final checkOnAccent = bold ? _hex(0xFFFFFFFF) : _hex(0xFF103B31);

    return _Palette(
      top: top,
      bottom: bottom,
      accent: accent,
      glow: _hex(0xFFFFFF, 24),
      glowTwo: _hex(0xF2B84B, 26),
      checkOnAccent: checkOnAccent,
    );
  }
}

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exitCode = 64;
    return;
  }

  final name = args[0];
  final style = args[1];
  stdout.writeln('Generating icon for $name ($style)');

  final palette = _Palette.forStyle(style);

  final opaque = img.Image(width: _size, height: _size, numChannels: 4);
  _paintBackground(opaque, palette);
  _paintSymbol(opaque, 1.0, palette);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: _rgba(0, 0, 0, 0));
  _paintSymbol(foreground, 0.74, palette);

  final directory = Directory('assets/icon');
  if (!directory.existsSync()) {
    directory.createSync(recursive: true);
  }
  File(
    '${directory.path}/app_icon.png',
  ).writeAsBytesSync(img.encodePng(opaque));
  File(
    '${directory.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln('Wrote assets/icon/app_icon.png and app_icon_foreground.png');
}

void _paintBackground(img.Image canvas, _Palette palette) {
  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    final r = (palette.top.r + (palette.bottom.r - palette.top.r) * t).round();
    final g = (palette.top.g + (palette.bottom.g - palette.top.g) * t).round();
    final b = (palette.top.b + (palette.bottom.b - palette.top.b) * t).round();
    for (var x = 0; x < _size; x++) {
      canvas.setPixelRgba(x, y, r, g, b, 255);
    }
  }

  img.fillCircle(
    canvas,
    x: 812,
    y: 184,
    radius: 300,
    color: palette.glow,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 164,
    y: 868,
    radius: 260,
    color: palette.glowTwo,
    antialias: true,
  );
}

void _paintSymbol(img.Image canvas, double s, _Palette palette) {
  final cx = 512.0;
  final cy = 512.0;

  final white = _rgba(255, 253, 247);
  final deepTeal = _hex(0xFF1F6A50);
  final softTeal = _hex(0xFFB7D6CA);
  final shadow = _rgba(6, 40, 33, 55);

  final cardW = 560 * s;
  final cardH = 660 * s;
  final cardLeft = cx - cardW / 2;
  final cardRight = cx + cardW / 2;
  final cardTop = cy - cardH / 2;
  final cardBottom = cy + cardH / 2;
  final cardRadius = (100 * s).round();

  img.fillRect(
    canvas,
    x1: (cardLeft - 6 * s).round(),
    y1: (cardTop + 24 * s).round(),
    x2: (cardRight + 6 * s).round(),
    y2: (cardBottom + 24 * s).round(),
    radius: cardRadius,
    color: shadow,
  );

  img.fillRect(
    canvas,
    x1: cardLeft.round(),
    y1: cardTop.round(),
    x2: cardRight.round(),
    y2: cardBottom.round(),
    radius: cardRadius,
    color: white,
  );

  final clipW = 196 * s;
  img.fillRect(
    canvas,
    x1: (cx - clipW / 2).round(),
    y1: (cardTop - 58 * s).round(),
    x2: (cx + clipW / 2).round(),
    y2: (cardTop + 64 * s).round(),
    radius: (34 * s).round(),
    color: white,
  );
  img.fillRect(
    canvas,
    x1: (cx - 44 * s).round(),
    y1: (cardTop - 16 * s).round(),
    x2: (cx + 44 * s).round(),
    y2: (cardTop + 6 * s).round(),
    radius: (11 * s).round(),
    color: deepTeal,
  );

  final rowYs = <double>[cy - 175 * s, cy - 15 * s, cy + 145 * s];
  final boxSize = 86 * s;
  final boxLeft = cardLeft + 68 * s;
  final lineLeft = boxLeft + boxSize + 34 * s;
  final lineRight = cardRight - 68 * s;
  final lineHeight = 32 * s;

  for (var i = 0; i < rowYs.length; i++) {
    final rowY = rowYs[i];
    final boxTop = rowY - boxSize / 2;
    final boxBottom = rowY + boxSize / 2;
    final boxRight = boxLeft + boxSize;

    if (i < 2) {
      img.fillRect(
        canvas,
        x1: boxLeft.round(),
        y1: boxTop.round(),
        x2: boxRight.round(),
        y2: boxBottom.round(),
        radius: (24 * s).round(),
        color: deepTeal,
      );
      final checkCx = boxLeft + boxSize / 2;
      final checkStroke = (13 * s).round().clamp(4, 60);
      img.drawLine(
        canvas,
        x1: (checkCx - 0.22 * boxSize).round(),
        y1: (rowY + 0.01 * boxSize).round(),
        x2: (checkCx - 0.05 * boxSize).round(),
        y2: (rowY + 0.18 * boxSize).round(),
        color: white,
        thickness: checkStroke,
        antialias: true,
      );
      img.drawLine(
        canvas,
        x1: (checkCx - 0.05 * boxSize).round(),
        y1: (rowY + 0.18 * boxSize).round(),
        x2: (checkCx + 0.24 * boxSize).round(),
        y2: (rowY - 0.17 * boxSize).round(),
        color: white,
        thickness: checkStroke,
        antialias: true,
      );
    } else {
      img.fillRect(
        canvas,
        x1: boxLeft.round(),
        y1: boxTop.round(),
        x2: boxRight.round(),
        y2: boxBottom.round(),
        radius: (24 * s).round(),
        color: softTeal,
      );
      final inset = 12 * s;
      img.fillRect(
        canvas,
        x1: (boxLeft + inset).round(),
        y1: (boxTop + inset).round(),
        x2: (boxRight - inset).round(),
        y2: (boxBottom - inset).round(),
        radius: (14 * s).round(),
        color: white,
      );
    }

    img.fillRect(
      canvas,
      x1: lineLeft.round(),
      y1: (rowY - lineHeight / 2).round(),
      x2: lineRight.round(),
      y2: (rowY + lineHeight / 2).round(),
      radius: (lineHeight / 2).round(),
      color: i < 2 ? deepTeal : softTeal,
    );
  }

  final badgeRadius = 128 * s;
  final badgeCx = cardRight - 22 * s;
  final badgeCy = cardBottom - 22 * s;

  img.fillCircle(
    canvas,
    x: badgeCx.round(),
    y: (badgeCy + 12 * s).round(),
    radius: badgeRadius.round(),
    color: shadow,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: badgeCx.round(),
    y: badgeCy.round(),
    radius: badgeRadius.round(),
    color: palette.accent,
    antialias: true,
  );

  final badgeStroke = (0.21 * badgeRadius).round().clamp(4, 60);
  final p1x = badgeCx - 0.42 * badgeRadius;
  final p1y = badgeCy + 0.02 * badgeRadius;
  final p2x = badgeCx - 0.11 * badgeRadius;
  final p2y = badgeCy + 0.34 * badgeRadius;
  final p3x = badgeCx + 0.43 * badgeRadius;
  final p3y = badgeCy - 0.32 * badgeRadius;

  img.drawLine(
    canvas,
    x1: p1x.round(),
    y1: p1y.round(),
    x2: p2x.round(),
    y2: p2y.round(),
    color: palette.checkOnAccent,
    thickness: badgeStroke,
    antialias: true,
  );
  img.drawLine(
    canvas,
    x1: p2x.round(),
    y1: p2y.round(),
    x2: p3x.round(),
    y2: p3y.round(),
    color: palette.checkOnAccent,
    thickness: badgeStroke,
    antialias: true,
  );
}
