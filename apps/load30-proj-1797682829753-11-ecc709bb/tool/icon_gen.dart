import 'dart:io';

import 'package:image/image.dart' as img;

const List<int> _primaries = <int>[
  0xFF2E6B57, // pine green
  0xFF2C5F7A, // slate blue
  0xFF4B4A8A, // indigo
  0xFF6B4C7A, // plum
];

const List<int> _accents = <int>[
  0xFF5AC18E, // fresh green
  0xFF63B3ED, // sky
  0xFF8B88E8, // periwinkle
  0xFFC084E0, // orchid
];

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Load Test 11';
  final String style = args.length > 1 ? args[1] : 'modern';

  final int seed = _hash('$name|$style');
  final bool modern = style.toLowerCase().contains('modern') ||
      style.toLowerCase().contains('material');
  final int primary = modern
      ? _primaries[0]
      : _primaries[seed % _primaries.length];
  final int accent = _accents[seed % _accents.length];

  final img.Image background = _background(primary, accent);
  final img.Image foreground = _foreground(primary, accent);

  final Directory dir = Directory('assets/icon')
    ..createSync(recursive: true);
  File('${dir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icon for $name ($style).');
}

img.Image _background(int primary, int accent) {
  final img.Image image = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(image, color: _c(primary));
  img.fillCircle(
    image,
    x: 870,
    y: 170,
    radius: 560,
    color: _c(_shift(primary, 0.14)),
  );
  img.fillCircle(
    image,
    x: 130,
    y: 910,
    radius: 520,
    color: _c(_shift(primary, -0.14)),
  );
  img.fillCircle(image, x: 846, y: 822, radius: 62, color: _c(accent));
  _drawChecklist(
    image,
    cardColor: 0xFFF7FBF8,
    ink: primary,
    accent: accent,
    cardSize: 520,
  );
  return image;
}

img.Image _foreground(int primary, int accent) {
  final img.Image image = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  img.fillCircle(image, x: 512, y: 512, radius: 320, color: _c(primary));
  img.fillCircle(
    image,
    x: 512,
    y: 532,
    radius: 292,
    color: _c(_shift(primary, 0.10)),
  );
  _drawChecklist(
    image,
    cardColor: 0xFFFFFFFF,
    ink: primary,
    accent: accent,
    cardSize: 460,
  );
  return image;
}

/// Draws a rounded checklist card with two completed rows and one open row.
/// Everything stays inside a 520 px box around the centre for the full icon,
/// and a 460 px box for the adaptive foreground.
void _drawChecklist(
  img.Image image, {
  required int cardColor,
  required int ink,
  required int accent,
  required int cardSize,
}) {
  final int left = (1024 - cardSize) ~/ 2;
  final int top = (1024 - cardSize) ~/ 2;
  final int right = left + cardSize;
  final int bottom = top + cardSize;

  img.fillRect(
    image,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    color: _c(cardColor),
    radius: (cardSize * 0.254).round(),
  );

  final int boxSize = (cardSize * 0.165).round();
  final int boxLeft = left + (cardSize * 0.142).round();
  final int lineStart = boxLeft + boxSize + (cardSize * 0.065).round();
  final int lineEnd = right - (cardSize * 0.135).round();
  final int lineHeight = (cardSize * 0.058).round();
  final int firstY = top + (cardSize * 0.185).round();
  final int rowGap = (cardSize * 0.233).round();
  final int muted = _mix(ink, cardColor, 0.52);

  final List<int> boxColors = <int>[ink, accent, muted];
  final List<int> lineColors = <int>[ink, accent, muted];

  for (var i = 0; i < 3; i++) {
    final bool done = i < 2;
    final int y = firstY + i * rowGap;

    if (done) {
      img.fillRect(
        image,
        x1: boxLeft,
        y1: y,
        x2: boxLeft + boxSize,
        y2: y + boxSize,
        color: _c(boxColors[i]),
        radius: (boxSize * 0.30).round(),
      );
      _drawCheck(
        image,
        left: boxLeft,
        top: y,
        size: boxSize,
        color: cardColor,
      );
    } else {
      img.drawRect(
        image,
        x1: boxLeft,
        y1: y,
        x2: boxLeft + boxSize,
        y2: y + boxSize,
        color: _c(muted),
        thickness: (boxSize * 0.12).round(),
        radius: (boxSize * 0.30).round(),
      );
    }

    final int lineY = y + (boxSize - lineHeight) ~/ 2;
    final int rowEnd =
        done ? lineEnd : lineEnd - (cardSize * 0.09).round();
    img.fillRect(
      image,
      x1: lineStart,
      y1: lineY,
      x2: rowEnd,
      y2: lineY + lineHeight,
      color: _c(lineColors[i]),
      radius: (lineHeight * 0.5).round(),
    );
  }
}

void _drawCheck(
  img.Image image, {
  required int left,
  required int top,
  required int size,
  required int color,
}) {
  final img.Color ink = _c(color);
  final int p1x = left + (size * 0.24).round();
  final int p1y = top + (size * 0.53).round();
  final int p2x = left + (size * 0.43).round();
  final int p2y = top + (size * 0.72).round();
  final int p3x = left + (size * 0.77).round();
  final int p3y = top + (size * 0.30).round();
  final int thickness = (size * 0.145).round();
  final int cap = (thickness * 0.5).round();

  img.fillCircle(image, x: p1x, y: p1y, radius: cap, color: ink);
  img.fillCircle(image, x: p2x, y: p2y, radius: cap, color: ink);
  img.fillCircle(image, x: p3x, y: p3y, radius: cap, color: ink);
  img.drawLine(
    image,
    x1: p1x,
    y1: p1y,
    x2: p2x,
    y2: p2y,
    color: ink,
    thickness: thickness,
    antialias: true,
  );
  img.drawLine(
    image,
    x1: p2x,
    y1: p2y,
    x2: p3x,
    y2: p3y,
    color: ink,
    thickness: thickness,
    antialias: true,
  );
}

img.ColorRgba8 _c(int argb) {
  return img.ColorRgba8(
    (argb >> 16) & 0xFF,
    (argb >> 8) & 0xFF,
    argb & 0xFF,
    (argb >> 24) & 0xFF,
  );
}

int _shift(int argb, double amount) {
  int channel(int shift) {
    final int value = (argb >> shift) & 0xFF;
    final int target = amount >= 0 ? 255 : 0;
    final int next = (value + (target - value) * amount.abs()).round();
    return next.clamp(0, 255).toInt();
  }

  return 0xFF000000 |
      (channel(16) << 16) |
      (channel(8) << 8) |
      channel(0);
}

int _mix(int from, int to, double t) {
  int channel(int shift) {
    final int a = (from >> shift) & 0xFF;
    final int b = (to >> shift) & 0xFF;
    final int value = (a + (b - a) * t).round();
    return value.clamp(0, 255).toInt();
  }

  return 0xFF000000 |
      (channel(16) << 16) |
      (channel(8) << 8) |
      channel(0);
}

int _hash(String input) {
  var hash = 0x811C9DC5;
  for (final int unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}
