import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

img.ColorRgba8 _col(int hex, [int alpha = 255]) => img.ColorRgba8(
      (hex >> 16) & 0xFF,
      (hex >> 8) & 0xFF,
      hex & 0xFF,
      alpha,
    );

img.ColorRgba8 _mix(img.Color a, img.Color b, double t) => img.ColorRgba8(
      (a.r + (b.r - a.r) * t).round(),
      (a.g + (b.g - a.g) * t).round(),
      (a.b + (b.b - a.b) * t).round(),
      (a.a + (b.a - a.a) * t).round(),
    );

int _stableHash(String value) {
  int hash = 0x811C9DC5;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

class _Ink {
  const _Ink();

  static final img.ColorRgba8 shadow = _col(0x0B1F18, 80);
  static final img.ColorRgba8 card = _col(0xF8F4E9);
  static final img.ColorRgba8 ink = _col(0x2F6B57);
  static final img.ColorRgba8 muted = _col(0x6D9988);
  static final img.ColorRgba8 pending = _col(0xA9C1B6);
  static final img.ColorRgba8 pendingLine = _col(0xC9D9D1);
  static final img.ColorRgba8 accent = _col(0xE8AA4A);
  static final img.ColorRgba8 accentDark = _col(0xB97C22);
}

void _drawChecklist(
  img.Image canvas, {
  required bool withShadow,
}) {
  const int left = 262;
  const int top = 226;
  const int right = 762;
  const int bottom = 794;

  if (withShadow) {
    img.fillRect(
      canvas,
      x1: left + 14,
      y1: top + 18,
      x2: right + 14,
      y2: bottom + 18,
      radius: 68,
      color: _Ink.shadow,
    );
  }

  img.fillRect(
    canvas,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    radius: 66,
    color: _Ink.card,
  );

  img.fillRect(
    canvas,
    x1: 440,
    y1: 198,
    x2: 600,
    y2: 272,
    radius: 32,
    color: _Ink.shadow,
  );
  img.fillRect(
    canvas,
    x1: 432,
    y1: 186,
    x2: 592,
    y2: 260,
    radius: 32,
    color: _Ink.accent,
  );
  img.fillRect(
    canvas,
    x1: 484,
    y1: 204,
    x2: 540,
    y2: 232,
    radius: 14,
    color: _Ink.accentDark,
  );

  const List<int> rowCenters = <int>[372, 500, 628];
  const List<int> lineEnds = <int>[668, 692, 632];

  for (int i = 0; i < rowCenters.length; i++) {
    final int cy = rowCenters[i];
    final bool done = i < 2;
    const int cx = 352;

    if (done) {
      img.fillCircle(
        canvas,
        x: cx,
        y: cy,
        radius: 34,
        color: _Ink.ink,
        antialias: true,
      );

      final List<List<int>> check = <List<int>>[
        <int>[cx - 14, cy + 2],
        <int>[cx - 3, cy + 14],
        <int>[cx + 18, cy - 13],
      ];
      for (int p = 0; p < check.length - 1; p++) {
        img.drawLine(
          canvas,
          x1: check[p][0],
          y1: check[p][1],
          x2: check[p + 1][0],
          y2: check[p + 1][1],
          color: _Ink.card,
          thickness: 14,
          antialias: true,
        );
      }
      for (final List<int> point in check) {
        img.fillCircle(
          canvas,
          x: point[0],
          y: point[1],
          radius: 7,
          color: _Ink.card,
          antialias: true,
        );
      }
    } else {
      img.fillCircle(
        canvas,
        x: cx,
        y: cy,
        radius: 34,
        color: _Ink.pending,
        antialias: true,
      );
      img.fillCircle(
        canvas,
        x: cx,
        y: cy,
        radius: 24,
        color: _Ink.card,
        antialias: true,
      );
    }

    img.fillRect(
      canvas,
      x1: 414,
      y1: cy - 11,
      x2: lineEnds[i],
      y2: cy + 11,
      radius: 11,
      color: done ? _Ink.muted : _Ink.pendingLine,
    );
  }
}

img.Image _renderBackground(int variant) {
  final img.Image canvas = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );

  final img.ColorRgba8 top = _col(0x163D2F);
  final img.ColorRgba8 bottom = _col(0x2F6B57);
  for (int y = 0; y < _size; y++) {
    img.fillRect(
      canvas,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: _mix(top, bottom, y / (_size - 1)),
      alphaBlend: false,
    );
  }

  if (variant.isEven) {
    img.fillCircle(
      canvas,
      x: 856,
      y: 138,
      radius: 336,
      color: _col(0x3A7D64),
      antialias: true,
    );
    img.fillCircle(
      canvas,
      x: 856,
      y: 138,
      radius: 248,
      color: _col(0x256349),
      antialias: true,
    );
    img.fillCircle(
      canvas,
      x: 74,
      y: 944,
      radius: 286,
      color: _col(0x22553F),
      antialias: true,
    );
  } else {
    img.fillCircle(
      canvas,
      x: 128,
      y: 116,
      radius: 300,
      color: _col(0x3A7D64),
      antialias: true,
    );
    img.fillCircle(
      canvas,
      x: 128,
      y: 116,
      radius: 214,
      color: _col(0x256349),
      antialias: true,
    );
    img.fillCircle(
      canvas,
      x: 930,
      y: 918,
      radius: 320,
      color: _col(0x22553F),
      antialias: true,
    );
  }

  img.fillCircle(
    canvas,
    x: 934,
    y: 940,
    radius: 28,
    color: _Ink.accent,
    antialias: true,
  );

  _drawChecklist(canvas, withShadow: true);
  return canvas;
}

img.Image _renderForeground() {
  final img.Image canvas = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(canvas, color: _col(0x000000, 0));
  _drawChecklist(canvas, withShadow: true);
  return canvas;
}

void main(List<String> args) {
  final String displayName = args.isNotEmpty ? args[0] : 'Stress 80';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int seed = _stableHash('$displayName|$style');
  final int variant = seed % 2;

  final Directory outputDir = Directory('assets/icon');
  outputDir.createSync(recursive: true);

  final File appIcon = File('${outputDir.path}/app_icon.png');
  final File foregroundIcon = File('${outputDir.path}/app_icon_foreground.png');

  appIcon.writeAsBytesSync(img.encodePng(_renderBackground(variant)));
  foregroundIcon.writeAsBytesSync(img.encodePng(_renderForeground()));

  stdout.writeln('Wrote ${appIcon.path}');
  stdout.writeln('Wrote ${foregroundIcon.path}');
}
