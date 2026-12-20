import 'dart:io';

import 'package:image/image.dart' as img;

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.accent,
    required this.accentDark,
    required this.card,
    required this.bar,
    required this.muted,
    required this.pending,
  });

  final List<int> bgTop;
  final List<int> bgBottom;
  final List<int> accent;
  final List<int> accentDark;
  final List<int> card;
  final List<int> bar;
  final List<int> muted;
  final List<int> pending;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    bgTop: <int>[14, 79, 71],
    bgBottom: <int>[5, 46, 42],
    accent: <int>[18, 165, 148],
    accentDark: <int>[11, 124, 112],
    card: <int>[242, 250, 247],
    bar: <int>[27, 64, 58],
    muted: <int>[109, 139, 134],
    pending: <int>[217, 235, 229],
  ),
  _Palette(
    bgTop: <int>[27, 42, 107],
    bgBottom: <int>[10, 18, 54],
    accent: <int>[91, 124, 250],
    accentDark: <int>[62, 91, 214],
    card: <int>[243, 245, 253],
    bar: <int>[30, 42, 85],
    muted: <int>[116, 129, 174],
    pending: <int>[220, 226, 247],
  ),
  _Palette(
    bgTop: <int>[107, 58, 18],
    bgBottom: <int>[46, 24, 6],
    accent: <int>[240, 160, 48],
    accentDark: <int>[199, 122, 18],
    card: <int>[252, 246, 238],
    bar: <int>[74, 45, 20],
    muted: <int>[154, 122, 91],
    pending: <int>[240, 225, 205],
  ),
];

int _stableHash(String input) {
  var hash = 0x811C9DC5;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}

img.Color _rgba(List<int> rgb, [int alpha = 255]) {
  return img.ColorRgba8(rgb[0], rgb[1], rgb[2], alpha);
}

List<int> _mix(List<int> a, List<int> b, double t) {
  return <int>[
    (a[0] + (b[0] - a[0]) * t).round(),
    (a[1] + (b[1] - a[1]) * t).round(),
    (a[2] + (b[2] - a[2]) * t).round(),
  ];
}

void _drawSymbol(img.Image image, _Palette palette) {
  final shadow = img.ColorRgba8(0, 0, 0, 72);
  img.fillRect(
    image,
    x1: 254,
    y1: 214,
    x2: 774,
    y2: 836,
    radius: 122,
    color: shadow,
  );

  img.fillRect(
    image,
    x1: 246,
    y1: 196,
    x2: 778,
    y2: 824,
    radius: 124,
    color: _rgba(palette.accentDark),
  );

  img.fillRect(
    image,
    x1: 262,
    y1: 212,
    x2: 762,
    y2: 808,
    radius: 110,
    color: _rgba(palette.card),
  );

  img.fillRect(
    image,
    x1: 444,
    y1: 180,
    x2: 580,
    y2: 256,
    radius: 36,
    color: _rgba(palette.accent),
  );

  img.fillRect(
    image,
    x1: 466,
    y1: 198,
    x2: 558,
    y2: 228,
    radius: 15,
    color: _rgba(palette.bar),
  );

  final rows = <List<int>>[
    <int>[404, 720],
    <int>[532, 686],
    <int>[660, 712],
  ];

  for (var row = 0; row < rows.length; row++) {
    final cy = rows[row][0];
    final barEnd = rows[row][1];
    final boxColor = row < 2 ? _rgba(palette.accent) : _rgba(palette.pending);

    img.fillRect(
      image,
      x1: 318,
      y1: cy - 48,
      x2: 414,
      y2: cy + 48,
      radius: 26,
      color: boxColor,
    );

    if (row < 2) {
      final white = _rgba(const <int>[255, 255, 255]);
      final p1 = <int>[342, cy + 1];
      final p2 = <int>[361, cy + 21];
      final p3 = <int>[393, cy - 18];
      img.drawLine(
        image,
        x1: p1[0],
        y1: p1[1],
        x2: p2[0],
        y2: p2[1],
        color: white,
        thickness: 16,
        antialias: true,
      );
      img.drawLine(
        image,
        x1: p2[0],
        y1: p2[1],
        x2: p3[0],
        y2: p3[1],
        color: white,
        thickness: 16,
        antialias: true,
      );
      for (final point in <List<int>>[p1, p2, p3]) {
        img.fillCircle(
          image,
          x: point[0],
          y: point[1],
          radius: 8,
          color: white,
          antialias: true,
        );
      }
    }

    final barColor = row < 2 ? palette.bar : palette.muted;
    img.fillRect(
      image,
      x1: 450,
      y1: cy - 21,
      x2: barEnd,
      y2: cy + 21,
      radius: 21,
      color: _rgba(barColor),
    );
  }
}

img.Image _renderBackground(_Palette palette, int size) {
  final image = img.Image(width: size, height: size, numChannels: 4);
  for (var y = 0; y < size; y++) {
    final color = _rgba(
      _mix(palette.bgTop, palette.bgBottom, y / (size - 1)),
    );
    img.fillRect(image, x1: 0, y1: y, x2: size - 1, y2: y, color: color);
  }

  img.fillCircle(
    image,
    x: 880,
    y: 110,
    radius: 320,
    color: _rgba(const <int>[255, 255, 255], 16),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 130,
    y: 920,
    radius: 290,
    color: _rgba(palette.accent, 46),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 940,
    y: 700,
    radius: 180,
    color: _rgba(palette.accent, 26),
    antialias: true,
  );
  return image;
}

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Load 2-0';
  final style = args.length > 1 ? args[1] : 'modern';
  final palette = _palettes[_stableHash('$name|$style') % _palettes.length];
  const size = 1024;

  final outDir = Directory('assets/icon');
  if (!outDir.existsSync()) {
    outDir.createSync(recursive: true);
  }

  final full = _renderBackground(palette, size);
  _drawSymbol(full, palette);
  File('${outDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));

  final foreground = img.Image(width: size, height: size, numChannels: 4);
  _drawSymbol(foreground, palette);
  File(
    '${outDir.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));
}
