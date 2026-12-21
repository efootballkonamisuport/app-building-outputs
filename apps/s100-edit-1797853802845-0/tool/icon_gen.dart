import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvas = 1024;

class _IconPalette {
  const _IconPalette({
    required this.background,
    required this.backgroundTint,
    required this.backgroundTintSoft,
    required this.halo,
    required this.surface,
    required this.primary,
    required this.accent,
  });

  final img.Color background;
  final img.Color backgroundTint;
  final img.Color backgroundTintSoft;
  final img.Color halo;
  final img.Color surface;
  final img.Color primary;
  final img.Color accent;
}

final img.Color _background = img.ColorRgba8(6, 74, 67, 255);
final img.Color _backgroundTint = img.ColorRgba8(13, 92, 82, 255);
final img.Color _backgroundTintSoft = img.ColorRgba8(10, 81, 73, 255);
final img.Color _halo = img.ColorRgba8(47, 128, 115, 255);
final img.Color _surface = img.ColorRgba8(247, 251, 248, 255);
final img.Color _primary = img.ColorRgba8(7, 86, 77, 255);

final List<img.Color> _accents = <img.Color>[
  img.ColorRgba8(255, 139, 115, 255),
  img.ColorRgba8(245, 190, 92, 255),
  img.ColorRgba8(126, 224, 197, 255),
];

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exitCode = 64;
    return;
  }

  final name = args[0];
  final style = args[1];
  final accent = _accents[_stableSeed('$name|$style') % _accents.length];
  final palette = _IconPalette(
    background: _background,
    backgroundTint: _backgroundTint,
    backgroundTintSoft: _backgroundTintSoft,
    halo: _halo,
    surface: _surface,
    primary: _primary,
    accent: accent,
  );

  final directory = Directory('assets/icon')..createSync(recursive: true);
  final icon = _drawIcon(palette, opaque: true);
  final foreground = _drawIcon(palette, opaque: false);

  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated Stress 0 launcher icons in ${directory.path}.');
}

img.Image _drawIcon(_IconPalette palette, {required bool opaque}) {
  final image = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );
  img.fill(
    image,
    color: opaque ? palette.background : img.ColorRgba8(0, 0, 0, 0),
  );

  if (opaque) {
    img.fillCircle(
      image,
      x: 890,
      y: 130,
      radius: 380,
      color: palette.backgroundTint,
      antialias: true,
    );
    img.fillCircle(
      image,
      x: 90,
      y: 940,
      radius: 310,
      color: palette.backgroundTintSoft,
      antialias: true,
    );
  }

  const center = _canvas ~/ 2;
  final discRadius = opaque ? 342 : 300;

  if (opaque) {
    img.fillCircle(
      image,
      x: center,
      y: center,
      radius: discRadius + 30,
      color: palette.halo,
      antialias: true,
    );
  }

  img.fillCircle(
    image,
    x: center,
    y: center,
    radius: discRadius,
    color: palette.surface,
    antialias: true,
  );

  const strokeWidth = 78;
  _stroke(
    image,
    x1: 378,
    y1: 520,
    x2: 478,
    y2: 620,
    color: palette.primary,
    width: strokeWidth,
  );
  _stroke(
    image,
    x1: 478,
    y1: 620,
    x2: 662,
    y2: 416,
    color: palette.primary,
    width: strokeWidth,
  );

  img.fillCircle(
    image,
    x: opaque ? 744 : 700,
    y: opaque ? 280 : 330,
    radius: opaque ? 54 : 42,
    color: palette.accent,
    antialias: true,
  );

  return image;
}

void _stroke(
  img.Image image, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required img.Color color,
  required int width,
}) {
  final radius = width ~/ 2;
  final dx = x2 - x1;
  final dy = y2 - y1;
  final distance = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(1, (distance / 4).ceil());
  for (var step = 0; step <= steps; step++) {
    final t = step / steps;
    img.fillCircle(
      image,
      x: (x1 + dx * t).round(),
      y: (y1 + dy * t).round(),
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}

int _stableSeed(String value) {
  var hash = 0x811C9DC5;
  for (final int unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash;
}
