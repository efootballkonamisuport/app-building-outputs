import 'dart:io';

import 'package:image/image.dart' as img;

const int _canvasSize = 1024;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load 5-1';
  final String style = args.length > 1 ? args[1] : 'modern';
  final _Palette palette = _paletteFor(style);

  final img.Image icon = _render(palette, withBackground: true);
  final img.Image foreground = _render(palette, withBackground: false);

  final Directory output = Directory('assets/icon')
    ..createSync(recursive: true);
  File('${output.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icon for $name using the $style style.');
}

img.Image _render(_Palette palette, {required bool withBackground}) {
  final img.Image canvas = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );

  if (withBackground) {
    final img.ColorRgba8 top = _rgb(palette.bgTop);
    final img.ColorRgba8 bottom = _rgb(palette.bgBottom);
    for (int y = 0; y < _canvasSize; y += 1) {
      final double t = y / (_canvasSize - 1);
      img.fillRect(
        canvas,
        x1: 0,
        y1: y,
        x2: _canvasSize - 1,
        y2: y,
        color: _mix(top, bottom, t),
      );
    }
    img.fillCircle(
      canvas,
      x: (_canvasSize * 0.84).round(),
      y: (_canvasSize * 0.16).round(),
      radius: (_canvasSize * 0.24).round(),
      color: _rgba(0xFFFFFF, 22),
      antialias: false,
    );
    img.fillCircle(
      canvas,
      x: (_canvasSize * 0.10).round(),
      y: (_canvasSize * 0.90).round(),
      radius: (_canvasSize * 0.20).round(),
      color: _rgba(palette.accent, 54),
      antialias: false,
    );
  }

  _drawChecklist(
    canvas,
    palette,
    withBackground ? 0.62 : 0.50,
    withShadow: withBackground,
  );
  return canvas;
}

void _drawChecklist(
  img.Image canvas,
  _Palette palette,
  double ratio, {
  required bool withShadow,
}) {
  final int cardW = (_canvasSize * ratio).round();
  final int cardH = (cardW * 0.88).round();
  final int left = (_canvasSize - cardW) ~/ 2;
  final int top = (_canvasSize - cardH) ~/ 2;
  final int radius = (cardW * 0.15).round();

  if (withShadow) {
    final int offset = (cardW * 0.03).round();
    img.fillRect(
      canvas,
      x1: left,
      y1: top + offset,
      x2: left + cardW - 1,
      y2: top + cardH - 1 + offset,
      color: _rgba(0x0F172A, 60),
      radius: radius,
    );
  }

  img.fillRect(
    canvas,
    x1: left,
    y1: top,
    x2: left + cardW - 1,
    y2: top + cardH - 1,
    color: _rgb(palette.card),
    radius: radius,
  );

  final int padX = (cardW * 0.10).round();
  final int box = (cardW * 0.16).round();
  final int gap = (box * 0.62).round();
  final int contentHeight = box * 3 + gap * 2;
  final int firstY = top + ((cardH - contentHeight) / 2).round();
  final int boxLeft = left + padX;
  final int barLeft = boxLeft + box + (cardW * 0.08).round();
  final int barRight = left + cardW - padX;
  final int barHeight = (box * 0.24).round();

  for (int row = 0; row < 3; row += 1) {
    final int rowY = firstY + row * (box + gap);

    if (row < 2) {
      img.fillRect(
        canvas,
        x1: boxLeft,
        y1: rowY,
        x2: boxLeft + box - 1,
        y2: rowY + box - 1,
        color: _rgb(palette.accent),
        radius: (box * 0.30).round(),
      );
      _drawCheck(canvas, boxLeft, rowY, box, _rgb(0xFFFFFF));
    } else {
      final int inset = (box * 0.11).round();
      img.fillRect(
        canvas,
        x1: boxLeft,
        y1: rowY,
        x2: boxLeft + box - 1,
        y2: rowY + box - 1,
        color: _rgb(palette.outline),
        radius: (box * 0.30).round(),
      );
      img.fillRect(
        canvas,
        x1: boxLeft + inset,
        y1: rowY + inset,
        x2: boxLeft + box - 1 - inset,
        y2: rowY + box - 1 - inset,
        color: _rgb(palette.card),
        radius: ((box - inset * 2) * 0.26).round(),
      );
    }

    final int barWidth =
        row == 2 ? ((barRight - barLeft) * 0.62).round() : (barRight - barLeft);
    final int barY = rowY + (box - barHeight) ~/ 2;
    img.fillRect(
      canvas,
      x1: barLeft,
      y1: barY,
      x2: barLeft + barWidth - 1,
      y2: barY + barHeight - 1,
      color: _rgb(row == 2 ? palette.barLight : palette.bar),
      radius: barHeight ~/ 2,
    );
  }
}

void _drawCheck(
  img.Image canvas,
  int left,
  int top,
  int box,
  img.Color color,
) {
  final int thickness = (box * 0.13).round().clamp(2, box);
  final int x1 = left + (box * 0.24).round();
  final int y1 = top + (box * 0.52).round();
  final int x2 = left + (box * 0.43).round();
  final int y2 = top + (box * 0.71).round();
  final int x3 = left + (box * 0.77).round();
  final int y3 = top + (box * 0.29).round();

  img.drawLine(
    canvas,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
    antialias: false,
  );
  img.drawLine(
    canvas,
    x1: x2,
    y1: y2,
    x2: x3,
    y2: y3,
    color: color,
    thickness: thickness,
    antialias: false,
  );

  final int cap = thickness ~/ 2;
  for (final (int x, int y) in <(int, int)>[(x1, y1), (x2, y2), (x3, y3)]) {
    img.fillCircle(
      canvas,
      x: x,
      y: y,
      radius: cap,
      color: color,
      antialias: false,
    );
  }
}

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.card,
    required this.bar,
    required this.barLight,
    required this.outline,
    required this.accent,
  });

  final int bgTop;
  final int bgBottom;
  final int card;
  final int bar;
  final int barLight;
  final int outline;
  final int accent;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    bgTop: 0x312E81,
    bgBottom: 0x4F46E5,
    card: 0xF8FAFC,
    bar: 0x64748B,
    barLight: 0xCBD5E1,
    outline: 0xCBD5E1,
    accent: 0x0F766E,
  ),
  _Palette(
    bgTop: 0x4A044E,
    bgBottom: 0x9D174D,
    card: 0xFDF4FF,
    bar: 0x6B7280,
    barLight: 0xE5E7EB,
    outline: 0xE9D5FF,
    accent: 0xBE185D,
  ),
  _Palette(
    bgTop: 0x064E3B,
    bgBottom: 0x0F766E,
    card: 0xF7FEE7,
    bar: 0x4B5563,
    barLight: 0xD1D5DB,
    outline: 0xBBF7D0,
    accent: 0xB45309,
  ),
];

_Palette _paletteFor(String style) {
  final String key = style.toLowerCase();
  if (key.contains('warm') || key.contains('rose') || key.contains('playful')) {
    return _palettes[1];
  }
  if (key.contains('forest') ||
      key.contains('calm') ||
      key.contains('nature')) {
    return _palettes[2];
  }
  if (key.contains('modern') || key.isEmpty) {
    return _palettes[0];
  }
  final int hash = key.codeUnits.fold<int>(
    0,
    (int value, int unit) => (value * 31 + unit) & 0x7FFFFFFF,
  );
  return _palettes[hash % _palettes.length];
}

img.ColorRgba8 _rgb(int value) => _rgba(value, 255);

img.ColorRgba8 _rgba(int value, int alpha) {
  return img.ColorRgba8(
    (value >> 16) & 0xFF,
    (value >> 8) & 0xFF,
    value & 0xFF,
    alpha,
  );
}

img.ColorRgba8 _mix(img.ColorRgba8 from, img.ColorRgba8 to, double t) {
  int channel(num start, num end) =>
      (start + (end - start) * t).round().clamp(0, 255).toInt();
  return img.ColorRgba8(
    channel(from.r, to.r),
    channel(from.g, to.g),
    channel(from.b, to.b),
    channel(from.a, to.a),
  );
}
