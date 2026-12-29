import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'متجر إلكتروني';
  final style = args.length > 1 ? args[1] : 'modern_m3';
  final palette = _palettes[_stableHash('$name|$style') % _palettes.length];

  final icon = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(icon, color: palette.primary);
  img.fillCircle(
    icon,
    x: 900,
    y: 70,
    radius: 430,
    color: palette.bloom,
    antialias: true,
  );
  img.fillCircle(
    icon,
    x: 70,
    y: 990,
    radius: 360,
    color: palette.dark,
    antialias: true,
  );
  img.fillCircle(
    icon,
    x: 512,
    y: 512,
    radius: 336,
    color: palette.halo,
    antialias: true,
  );
  _drawStoreBag(
    icon,
    originX: 488,
    originY: 476,
    scale: 1.0,
    palette: palette,
  );

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawStoreBag(
    foreground,
    originX: 512,
    originY: 476,
    scale: 1.0,
    palette: palette,
  );

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File(
    '${directory.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln('Generated launcher icons for "$name" ($style).');
}

void _drawStoreBag(
  img.Image canvas, {
  required double originX,
  required double originY,
  required double scale,
  required _Palette palette,
}) {
  int tx(num x) => (originX + (x - 512.0) * scale).round();
  int ty(num y) => (originY + (y - 512.0) * scale).round();
  int rr(num radius) => math.max(1, (radius * scale).round());

  void arcStroke({
    required double cx,
    required double cy,
    required double radius,
    required double strokeRadius,
    required img.Color color,
  }) {
    const steps = 180;
    for (var step = 0; step <= steps; step++) {
      final angle = math.pi + math.pi * step / steps;
      final x = cx + radius * math.cos(angle);
      final y = cy + radius * math.sin(angle);
      img.fillCircle(
        canvas,
        x: tx(x),
        y: ty(y),
        radius: rr(strokeRadius),
        color: color,
        antialias: true,
      );
    }
  }

  void polyline(List<List<double>> points, img.Color color, double stroke) {
    for (var i = 0; i < points.length - 1; i++) {
      final start = points[i];
      final end = points[i + 1];
      final dx = end[0] - start[0];
      final dy = end[1] - start[1];
      final distance = math.sqrt(dx * dx + dy * dy);
      final steps = math.max(2, (distance * 2).round());
      for (var step = 0; step <= steps; step++) {
        final t = step / steps;
        img.fillCircle(
          canvas,
          x: tx(start[0] + dx * t),
          y: ty(start[1] + dy * t),
          radius: rr(stroke),
          color: color,
          antialias: true,
        );
      }
    }
  }

  // Shopping bag handle: dark outline then light inner stroke.
  arcStroke(
    cx: 504,
    cy: 404,
    radius: 132,
    strokeRadius: 32,
    color: palette.dark,
  );
  arcStroke(
    cx: 504,
    cy: 404,
    radius: 132,
    strokeRadius: 22,
    color: palette.light,
  );

  // Bag body with a tonal outline so it also reads on light backgrounds.
  img.fillRect(
    canvas,
    x1: tx(278),
    y1: ty(394),
    x2: tx(730),
    y2: ty(862),
    radius: rr(102),
    color: palette.dark,
  );
  img.fillRect(
    canvas,
    x1: tx(288),
    y1: ty(404),
    x2: tx(720),
    y2: ty(852),
    radius: rr(92),
    color: palette.light,
  );

  // Payment receipt tucked inside the bag.
  img.fillRect(
    canvas,
    x1: tx(380),
    y1: ty(474),
    x2: tx(620),
    y2: ty(752),
    radius: rr(34),
    color: palette.dark,
  );
  img.fillRect(
    canvas,
    x1: tx(388),
    y1: ty(482),
    x2: tx(612),
    y2: ty(744),
    radius: rr(28),
    color: palette.paper,
  );
  final lines = <List<num>>[
    [428, 534, 576, 552],
    [428, 580, 576, 598],
    [428, 626, 532, 644],
  ];
  for (final line in lines) {
    img.fillRect(
      canvas,
      x1: tx(line[0]),
      y1: ty(line[1]),
      x2: tx(line[2]),
      y2: ty(line[3]),
      radius: rr(9),
      color: palette.dark,
    );
  }

  // Approval badge overlapping the lower corner: the admin approves the order.
  img.fillCircle(
    canvas,
    x: tx(668),
    y: ty(786),
    radius: rr(98),
    color: palette.dark,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: tx(668),
    y: ty(786),
    radius: rr(88),
    color: palette.accent,
    antialias: true,
  );
  polyline(
    const [
      [634.0, 788.0],
      [660.0, 814.0],
      [704.0, 762.0],
    ],
    palette.check,
    11,
  );
}

class _Palette {
  final img.Color primary;
  final img.Color dark;
  final img.Color bloom;
  final img.Color halo;
  final img.Color accent;
  final img.Color check;
  final img.Color paper;
  final img.Color light;

  const _Palette({
    required this.primary,
    required this.dark,
    required this.bloom,
    required this.halo,
    required this.accent,
    required this.check,
    required this.paper,
    required this.light,
  });
}

final img.Color _light = img.ColorRgb8(248, 251, 249);

final List<_Palette> _palettes = [
  _Palette(
    primary: img.ColorRgb8(0, 105, 92),
    dark: img.ColorRgb8(0, 73, 64),
    bloom: img.ColorRgb8(10, 129, 117),
    halo: img.ColorRgb8(8, 116, 104),
    accent: img.ColorRgb8(255, 200, 87),
    check: img.ColorRgb8(0, 66, 58),
    paper: img.ColorRgb8(255, 231, 191),
    light: _light,
  ),
  _Palette(
    primary: img.ColorRgb8(0, 96, 100),
    dark: img.ColorRgb8(0, 68, 72),
    bloom: img.ColorRgb8(0, 124, 129),
    halo: img.ColorRgb8(4, 110, 114),
    accent: img.ColorRgb8(255, 190, 92),
    check: img.ColorRgb8(0, 62, 66),
    paper: img.ColorRgb8(255, 232, 196),
    light: _light,
  ),
  _Palette(
    primary: img.ColorRgb8(27, 94, 82),
    dark: img.ColorRgb8(17, 68, 59),
    bloom: img.ColorRgb8(42, 122, 108),
    halo: img.ColorRgb8(34, 108, 95),
    accent: img.ColorRgb8(255, 202, 40),
    check: img.ColorRgb8(20, 62, 54),
    paper: img.ColorRgb8(255, 230, 184),
    light: _light,
  ),
];

int _stableHash(String input) {
  var hash = 2166136261;
  for (final code in input.codeUnits) {
    hash ^= code;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}
