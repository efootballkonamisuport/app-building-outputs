import 'dart:io';

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Icon Probe';
  final String style = args.length > 1 ? args[1] : 'signature';
  final String lowerStyle = style.toLowerCase();

  final bool midnight = lowerStyle.contains('dark') ||
      lowerStyle.contains('midnight') ||
      lowerStyle.contains('noir');

  final img.ColorRgba8 background = _hex(midnight ? 0x142F28 : 0x1E4B40);
  final img.ColorRgba8 glow = _hex(0x2E6B5B, 90);
  final img.ColorRgba8 glowSoft = _hex(0x8FD3BC, 36);
  final img.ColorRgba8 paper = _hex(0xFBF7ED);
  final img.ColorRgba8 shadow = _hex(0x081C17, 110);
  final img.ColorRgba8 ink = _hex(0x2E6B5B);
  final img.ColorRgba8 line = _hex(0xC3D0C7);
  final img.ColorRgba8 amber = _hex(0xE8A44C);

  final img.Image opaque = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(opaque, color: background);
  img.fillCircle(opaque,
      x: 812, y: 148, radius: 300, color: glow, antialias: true);
  img.fillCircle(opaque,
      x: 168, y: 904, radius: 250, color: glowSoft, antialias: true);

  _drawPage(opaque,
      paper: paper,
      shadow: shadow,
      ink: ink,
      line: line,
      amber: amber,
      withShadow: true);

  final img.Image foreground =
      img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(foreground, color: _hex(0x000000, 0));
  _drawPage(foreground,
      paper: paper,
      shadow: shadow,
      ink: ink,
      line: line,
      amber: amber,
      withShadow: false);

  Directory('assets/icon').createSync(recursive: true);
  File('assets/icon/app_icon.png')
      .writeAsBytesSync(img.encodePng(opaque, level: 9));
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 9));

  stdout.writeln('Generated icon for "$name" (style: $style).');
}

void _drawPage(
  img.Image canvas, {
  required img.Color paper,
  required img.Color shadow,
  required img.Color ink,
  required img.Color line,
  required img.Color amber,
  required bool withShadow,
}) {
  if (withShadow) {
    img.fillRect(
      canvas,
      x1: 250,
      y1: 220,
      x2: 806,
      y2: 846,
      radius: 104,
      color: shadow,
    );
  }

  img.fillRect(
    canvas,
    x1: 232,
    y1: 196,
    x2: 792,
    y2: 828,
    radius: 96,
    color: paper,
  );

  img.fillRect(
    canvas,
    x1: 604,
    y1: 196,
    x2: 688,
    y2: 360,
    radius: 10,
    color: amber,
  );
  img.fillPolygon(
    canvas,
    vertices: <img.Point>[
      img.Point(604, 360),
      img.Point(688, 360),
      img.Point(646, 316),
    ],
    color: paper,
  );
  img.fillRect(
    canvas,
    x1: 320,
    y1: 372,
    x2: 568,
    y2: 418,
    radius: 23,
    color: ink,
  );
  img.fillRect(
    canvas,
    x1: 320,
    y1: 468,
    x2: 680,
    y2: 504,
    radius: 18,
    color: line,
  );
  img.fillRect(
    canvas,
    x1: 320,
    y1: 544,
    x2: 640,
    y2: 580,
    radius: 18,
    color: line,
  );
  img.fillRect(
    canvas,
    x1: 320,
    y1: 620,
    x2: 560,
    y2: 656,
    radius: 18,
    color: line,
  );
  img.fillRect(
    canvas,
    x1: 320,
    y1: 696,
    x2: 472,
    y2: 732,
    radius: 18,
    color: line,
  );

  img.fillCircle(canvas,
      x: 664, y: 704, radius: 30, color: amber, antialias: true);
}

img.ColorRgba8 _hex(int hex, [int alpha = 255]) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}
