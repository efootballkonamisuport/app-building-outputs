import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// Deterministic launcher icon generator for Load 34-1.
///
/// Usage: dart run tool/icon_gen.dart <display name> <style>
///
/// The symbol is a daily progress ring with a bold check mark and a warm
/// accent knob, drawn from scratch with the image package.
void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Load 34-1';
  final style = args.length > 1 ? args[1] : 'modern';

  final palette = _paletteFor('$name|$style');

  Directory('assets/icon').createSync(recursive: true);

  final icon = img.Image(width: 1024, height: 1024, numChannels: 4);
  _paintBackground(icon, palette);
  _drawSymbol(icon, palette, 1.06);
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(icon));

  final foreground = img.Image(width: 1024, height: 1024, numChannels: 4);
  _drawSymbol(foreground, palette, 0.92);
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for $name ($style).');
}

class _Palette {
  const _Palette({
    required this.top,
    required this.bottom,
    required this.glow,
    required this.ring,
    required this.check,
    required this.knob,
  });

  final int top;
  final int bottom;
  final int glow;
  final int ring;
  final int check;
  final int knob;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    top: 0x163A2E,
    bottom: 0x2F6B57,
    glow: 0x4C9A7C,
    ring: 0xA8E6C1,
    check: 0xF7FBF8,
    knob: 0xFFD66B,
  ),
  _Palette(
    top: 0x123B3A,
    bottom: 0x1F6F6B,
    glow: 0x4FA8A2,
    ring: 0xA5E7E0,
    check: 0xF6FCFB,
    knob: 0xFFC857,
  ),
  _Palette(
    top: 0x1B3348,
    bottom: 0x2F5D7C,
    glow: 0x5B93B8,
    ring: 0xB5D8F2,
    check: 0xF7FAFD,
    knob: 0xFFCF6B,
  ),
  _Palette(
    top: 0x2A3B1F,
    bottom: 0x4E7A3A,
    glow: 0x7DAA5E,
    ring: 0xCDEBA8,
    check: 0xFAFDF6,
    knob: 0xFFD166,
  ),
];

_Palette _paletteFor(String seed) {
  var hash = 7;
  for (final unit in seed.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return _palettes[hash % _palettes.length];
}

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  factory _Rgb.fromHex(int hex) =>
      _Rgb((hex >> 16) & 0xFF, (hex >> 8) & 0xFF, hex & 0xFF);

  final int r;
  final int g;
  final int b;
}

double _lerp(double a, double b, double t) => a + (b - a) * t;

img.Color _color(int hex, [int alpha = 255]) => img.ColorRgba8(
      (hex >> 16) & 0xFF,
      (hex >> 8) & 0xFF,
      hex & 0xFF,
      alpha,
    );

void _paintBackground(img.Image image, _Palette palette) {
  final top = _Rgb.fromHex(palette.top);
  final bottom = _Rgb.fromHex(palette.bottom);
  final glow = _Rgb.fromHex(palette.glow);

  const glowX = 300.0;
  const glowY = 230.0;
  const glowRadius = 720.0;

  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      final t = ((x + y) / (image.width + image.height - 2)).clamp(0.0, 1.0);
      var r = _lerp(top.r.toDouble(), bottom.r.toDouble(), t);
      var g = _lerp(top.g.toDouble(), bottom.g.toDouble(), t);
      var b = _lerp(top.b.toDouble(), bottom.b.toDouble(), t);

      final dx = x - glowX;
      final dy = y - glowY;
      final distance = math.sqrt(dx * dx + dy * dy) / glowRadius;
      final falloff = (1.0 - distance).clamp(0.0, 1.0);
      final glowAmount = falloff * falloff * 0.34;

      r = _lerp(r, glow.r.toDouble(), glowAmount);
      g = _lerp(g, glow.g.toDouble(), glowAmount);
      b = _lerp(b, glow.b.toDouble(), glowAmount);

      image.setPixelRgba(
        x,
        y,
        r.round().clamp(0, 255),
        g.round().clamp(0, 255),
        b.round().clamp(0, 255),
        255,
      );
    }
  }
}

void _drawSymbol(img.Image image, _Palette palette, double scale) {
  const cx = 512.0;
  const cy = 512.0;

  final ringRadius = 296.0 * scale;
  final halfStroke = 30.0 * scale;

  final ringColor = _color(palette.ring);
  final checkColor = _color(palette.check);
  final knobColor = _color(palette.knob);

  const startDegrees = -90.0;
  const sweepDegrees = 300.0;
  const steps = 260;

  for (var i = 0; i <= steps; i++) {
    final angle = (startDegrees + sweepDegrees * (i / steps)) * math.pi / 180.0;
    final x = cx + ringRadius * math.cos(angle);
    final y = cy + ringRadius * math.sin(angle);
    img.fillCircle(
      image,
      x: x.round(),
      y: y.round(),
      radius: halfStroke.round(),
      color: ringColor,
      antialias: true,
    );
  }

  final endAngle = (startDegrees + sweepDegrees) * math.pi / 180.0;
  final knobX = cx + ringRadius * math.cos(endAngle);
  final knobY = cy + ringRadius * math.sin(endAngle);
  img.fillCircle(
    image,
    x: knobX.round(),
    y: knobY.round(),
    radius: (halfStroke * 1.36).round(),
    color: knobColor,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: knobX.round(),
    y: knobY.round(),
    radius: (halfStroke * 0.46).round(),
    color: checkColor,
    antialias: true,
  );

  final thickness = 62.0 * scale;
  final brushRadius = thickness / 2.0;
  final points = <List<double>>[
    <double>[cx - 118.0 * scale, cy + 8.0 * scale],
    <double>[cx - 28.0 * scale, cy + 98.0 * scale],
    <double>[cx + 132.0 * scale, cy - 92.0 * scale],
  ];

  for (var i = 0; i < points.length - 1; i++) {
    _brushLine(
      image,
      points[i][0],
      points[i][1],
      points[i + 1][0],
      points[i + 1][1],
      brushRadius,
      checkColor,
    );
  }
}

/// Draws a thick, round-capped line by stamping overlapping circles.
void _brushLine(
  img.Image image,
  double x1,
  double y1,
  double x2,
  double y2,
  double radius,
  img.Color color,
) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final distance = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(1, (distance / (radius * 0.2)).ceil());

  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    img.fillCircle(
      image,
      x: (x1 + dx * t).round(),
      y: (y1 + dy * t).round(),
      radius: radius.round(),
      color: color,
      antialias: true,
    );
  }
}
