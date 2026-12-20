import 'dart:io';

import 'package:image/image.dart' as img;

const int _canvasSize = 1024;

class _Palette {
  const _Palette({
    required this.background,
    required this.backgroundTone,
    required this.backgroundAccent,
    required this.card,
    required this.shadow,
    required this.line,
    required this.check,
    required this.accent,
  });

  final img.Color background;
  final img.Color backgroundTone;
  final img.Color backgroundAccent;
  final img.Color card;
  final img.Color shadow;
  final img.Color line;
  final img.Color check;
  final img.Color accent;
}

final List<_Palette> _palettes = [
  _Palette(
    background: img.ColorRgba8(37, 48, 120, 255),
    backgroundTone: img.ColorRgba8(51, 65, 160, 255),
    backgroundAccent: img.ColorRgba8(63, 91, 217, 255),
    card: img.ColorRgba8(246, 247, 255, 255),
    shadow: img.ColorRgba8(24, 32, 86, 255),
    line: img.ColorRgba8(198, 207, 244, 255),
    check: img.ColorRgba8(63, 91, 217, 255),
    accent: img.ColorRgba8(255, 182, 72, 255),
  ),
  _Palette(
    background: img.ColorRgba8(13, 61, 57, 255),
    backgroundTone: img.ColorRgba8(21, 86, 81, 255),
    backgroundAccent: img.ColorRgba8(14, 138, 110, 255),
    card: img.ColorRgba8(243, 251, 248, 255),
    shadow: img.ColorRgba8(7, 40, 37, 255),
    line: img.ColorRgba8(190, 230, 219, 255),
    check: img.ColorRgba8(14, 138, 110, 255),
    accent: img.ColorRgba8(255, 184, 77, 255),
  ),
  _Palette(
    background: img.ColorRgba8(46, 36, 96, 255),
    backgroundTone: img.ColorRgba8(64, 50, 128, 255),
    backgroundAccent: img.ColorRgba8(123, 79, 201, 255),
    card: img.ColorRgba8(248, 245, 255, 255),
    shadow: img.ColorRgba8(28, 22, 64, 255),
    line: img.ColorRgba8(214, 202, 244, 255),
    check: img.ColorRgba8(108, 67, 190, 255),
    accent: img.ColorRgba8(255, 182, 72, 255),
  ),
];

int _stableHash(String value) {
  var hash = 0x811C9DC5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Load 4-0';
  final style = args.length > 1 ? args[1] : 'Modern (Material 3)';
  final seed = _stableHash('$name|$style');
  final palette = _palettes[(seed ~/ 5) % _palettes.length];
  final variant = seed % 4;

  final background = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  img.fill(background, color: palette.background);
  _drawBackdrop(background, palette, variant);
  _drawChecklist(background, palette);

  final foreground = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawChecklist(foreground, palette);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated icons for "$name" using style "$style".');
}

void _drawBackdrop(img.Image canvas, _Palette palette, int variant) {
  final toneRadius = 360 + variant * 24;
  img.fillCircle(
    canvas,
    x: 830 - variant * 16,
    y: 190 + variant * 12,
    radius: toneRadius,
    color: palette.backgroundTone,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 90 + variant * 14,
    y: 980 - variant * 10,
    radius: 360 - variant * 18,
    color: palette.backgroundAccent,
    antialias: true,
  );
  img.drawCircle(
    canvas,
    x: 890 - variant * 20,
    y: 900,
    radius: 210 + variant * 16,
    color: palette.backgroundAccent,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 154,
    y: 162 + variant * 10,
    radius: 26,
    color: palette.accent,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 202,
    y: 186 + variant * 10,
    radius: 11,
    color: palette.accent,
    antialias: true,
  );
}

void _drawChecklist(img.Image canvas, _Palette palette) {
  const left = 250;
  const top = 232;
  const right = 774;
  const bottom = 784;
  const cardRadius = 116;

  img.fillRect(
    canvas,
    x1: left,
    y1: top + 22,
    x2: right,
    y2: bottom + 22,
    radius: cardRadius,
    color: palette.shadow,
  );
  img.fillRect(
    canvas,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    radius: cardRadius,
    color: palette.card,
  );

  img.fillRect(
    canvas,
    x1: 340,
    y1: 302,
    x2: 498,
    y2: 328,
    radius: 13,
    color: palette.accent,
  );
  img.fillCircle(
    canvas,
    x: 528,
    y: 315,
    radius: 13,
    color: palette.accent,
    antialias: true,
  );

  const circleX = 374;
  const circleRadius = 43;
  final rowCenters = <int>[438, 554, 670];

  for (var row = 0; row < rowCenters.length; row += 1) {
    final centerY = rowCenters[row];
    final checked = row < 2;

    img.fillRect(
      canvas,
      x1: 448,
      y1: centerY - 15,
      x2: checked ? 696 : 640,
      y2: centerY + 15,
      radius: 15,
      color: palette.line,
    );

    if (checked) {
      img.fillCircle(
        canvas,
        x: circleX,
        y: centerY,
        radius: circleRadius,
        color: palette.check,
        antialias: true,
      );
      final checkPoints = <List<int>>[
        [circleX - 21, centerY + 1],
        [circleX - 6, centerY + 16],
        [circleX + 23, centerY - 17],
      ];
      for (var i = 0; i < checkPoints.length - 1; i += 1) {
        img.drawLine(
          canvas,
          x1: checkPoints[i][0],
          y1: checkPoints[i][1],
          x2: checkPoints[i + 1][0],
          y2: checkPoints[i + 1][1],
          color: palette.card,
          thickness: 12,
          antialias: true,
        );
      }
      for (final point in checkPoints) {
        img.fillCircle(
          canvas,
          x: point[0],
          y: point[1],
          radius: 6,
          color: palette.card,
          antialias: true,
        );
      }
    } else {
      img.fillCircle(
        canvas,
        x: circleX,
        y: centerY,
        radius: circleRadius,
        color: palette.check,
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: circleX,
        y: centerY,
        radius: circleRadius - 12,
        color: palette.card,
        antialias: true,
      );
    }
  }
}
