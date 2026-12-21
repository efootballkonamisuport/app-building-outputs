import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.ring,
    required this.accent,
  });

  final int bgTop;
  final int bgBottom;
  final int ring;
  final int accent;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    bgTop: 0xFF0F4C46,
    bgBottom: 0xFF062522,
    ring: 0xFF7DE2D1,
    accent: 0xFFFFD166,
  ),
  _Palette(
    bgTop: 0xFF22306B,
    bgBottom: 0xFF0D1638,
    ring: 0xFFA9BCFF,
    accent: 0xFFFFD27A,
  ),
  _Palette(
    bgTop: 0xFF472257,
    bgBottom: 0xFF1F0E2B,
    ring: 0xFFF0B7FF,
    accent: 0xFFFFE08A,
  ),
  _Palette(
    bgTop: 0xFF1B4227,
    bgBottom: 0xFF081D10,
    ring: 0xFFA5E6A3,
    accent: 0xFFF7E27C,
  ),
  _Palette(
    bgTop: 0xFF4E2A24,
    bgBottom: 0xFF23100D,
    ring: 0xFFFFB9A6,
    accent: 0xFFFFE08A,
  ),
];

void main(List<String> args) {
  final String name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Habit Tracker';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int seed = _checksum('$name|${style.toLowerCase()}');
  final _Palette palette = _palettes[seed % _palettes.length];

  Directory('assets/icon').createSync(recursive: true);

  final img.Image opaque = _render(
    palette: palette,
    withBackground: true,
  );
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(opaque));

  final img.Image foreground = _render(
    palette: palette,
    withBackground: false,
  );
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for "$name" (style: $style).');
}

int _checksum(String text) {
  var hash = 7;
  for (final int unit in text.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

double _lerp(double a, double b, double t) => a + (b - a) * t;

double _clamp01(double value) => value < 0 ? 0 : (value > 1 ? 1 : value);

// Draws a progress ring with a leading gap, a warm check mark and a small
// bead at the end of the arc. This is a habit checklist: a checkbox inside a
// ring that fills up as the day is completed.
img.Image _render({
  required _Palette palette,
  required bool withBackground,
}) {
  const int size = 1024;
  final img.Image image = img.Image(
    width: size,
    height: size,
    numChannels: 4,
  );

  final double cx = size / 2;
  final double cy = size / 2;

  final double bgTopR = ((palette.bgTop >> 16) & 0xFF).toDouble();
  final double bgTopG = ((palette.bgTop >> 8) & 0xFF).toDouble();
  final double bgTopB = (palette.bgTop & 0xFF).toDouble();
  final double bgBottomR = ((palette.bgBottom >> 16) & 0xFF).toDouble();
  final double bgBottomG = ((palette.bgBottom >> 8) & 0xFF).toDouble();
  final double bgBottomB = (palette.bgBottom & 0xFF).toDouble();

  final double ringR = ((palette.ring >> 16) & 0xFF).toDouble();
  final double ringG = ((palette.ring >> 8) & 0xFF).toDouble();
  final double ringB = (palette.ring & 0xFF).toDouble();

  final double accentR = ((palette.accent >> 16) & 0xFF).toDouble();
  final double accentG = ((palette.accent >> 8) & 0xFF).toDouble();
  final double accentB = (palette.accent & 0xFF).toDouble();

  // Geometry is scaled down for the foreground layer so the symbol sits
  // comfortably inside the central 66% adaptive-icon safe zone.
  final double ringRadius = withBackground ? 292.0 : 208.0;
  final double ringStroke = withBackground ? 62.0 : 46.0;
  final double halfStroke = ringStroke / 2;
  final double outerRadius = ringRadius + halfStroke;
  final double gapCenter = -math.pi / 2;
  final double gapHalf = 0.30;

  final double dotAngle = gapCenter - gapHalf - 0.035;
  final double dotX = cx + math.cos(dotAngle) * ringRadius;
  final double dotY = cy + math.sin(dotAngle) * ringRadius;
  final double dotRadius = ringStroke * 0.30;

  final double cs = withBackground ? 1.28 : 0.95;
  final double checkHalf = withBackground ? 32.0 : 23.0;
  final double p1x = cx - 118 * cs;
  final double p1y = cy + 6 * cs;
  final double p2x = cx - 34 * cs;
  final double p2y = cy + 92 * cs;
  final double p3x = cx + 128 * cs;
  final double p3y = cy - 86 * cs;

  final double haloRadius = outerRadius + 28;

  final List<double> px = <double>[0, 0, 0, 0];

  for (int y = 0; y < size; y++) {
    for (int x = 0; x < size; x++) {
      px[0] = 0;
      px[1] = 0;
      px[2] = 0;
      px[3] = 0;

      final double sxp = x + 0.5;
      final double syp = y + 0.5;
      final double dx = sxp - cx;
      final double dy = syp - cy;
      final double dist = math.sqrt(dx * dx + dy * dy);

      if (withBackground) {
        final double t = y / (size - 1);
        final double edgeX = dx / (size * 0.62);
        final double edgeY = dy / (size * 0.62);
        final double glow =
            _clamp01(1 - math.sqrt(edgeX * edgeX + edgeY * edgeY));
        final double glowAmount = glow * glow * 0.09;
        final double vignette = _clamp01((dist / (size * 0.72)) - 0.62) * 0.35;
        final double shade = 1 - vignette;

        px[0] = _lerp(_lerp(bgTopR, bgBottomR, t), ringR, glowAmount) * shade;
        px[1] = _lerp(_lerp(bgTopG, bgBottomG, t), ringG, glowAmount) * shade;
        px[2] = _lerp(_lerp(bgTopB, bgBottomB, t), ringB, glowAmount) * shade;
        px[3] = 1;

        // Thin decorative halo around the ring.
        final double halo = _clamp01(2.0 - (dist - haloRadius).abs()) * 0.12;
        _over(px, ringR, ringG, ringB, halo);
      }

      // Progress ring with a smooth antialiased edge.
      final double radial =
          _clamp01(halfStroke + 0.5 - (dist - ringRadius).abs());
      if (radial > 0) {
        final double angle = math.atan2(dy, dx);
        double diff = angle - gapCenter;
        diff = (diff + math.pi) % (2 * math.pi) - math.pi;
        final double gapCoverage =
            _clamp01((diff.abs() - gapHalf) / 0.03 + 0.5);
        final double coverage = radial * gapCoverage;
        if (coverage > 0) {
          _over(px, ringR, ringG, ringB, coverage);
        }
      }

      // Bead at the end of the arc.
      final double beadDx = sxp - dotX;
      final double beadDy = syp - dotY;
      final double beadDist = math.sqrt(beadDx * beadDx + beadDy * beadDy);
      _over(
        px,
        accentR,
        accentG,
        accentB,
        _clamp01(dotRadius + 0.5 - beadDist),
      );

      // Rounded check mark.
      final double d1 = _distanceToSegment(sxp, syp, p1x, p1y, p2x, p2y);
      final double d2 = _distanceToSegment(sxp, syp, p2x, p2y, p3x, p3y);
      final double checkDist = math.min(d1, d2);
      _over(
        px,
        accentR,
        accentG,
        accentB,
        _clamp01(checkHalf + 0.5 - checkDist),
      );

      if (px[3] > 0) {
        image.setPixelRgba(
          x,
          y,
          px[0].round().clamp(0, 255),
          px[1].round().clamp(0, 255),
          px[2].round().clamp(0, 255),
          (px[3] * 255).round().clamp(0, 255),
        );
      }
    }
  }

  return image;
}

// Source-over composite of a straight-alpha color onto px (r, g, b in 0..255,
// a in 0..1).
void _over(List<double> px, double cr, double cg, double cb, double coverage) {
  if (coverage <= 0) return;
  final double sa = _clamp01(coverage);
  final double da = px[3];
  final double outA = sa + da * (1 - sa);
  if (outA <= 0) return;
  px[0] = (cr * sa + px[0] * da * (1 - sa)) / outA;
  px[1] = (cg * sa + px[1] * da * (1 - sa)) / outA;
  px[2] = (cb * sa + px[2] * da * (1 - sa)) / outA;
  px[3] = outA;
}

double _distanceToSegment(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
) {
  final double abx = bx - ax;
  final double aby = by - ay;
  final double apx = px - ax;
  final double apy = py - ay;
  final double len2 = abx * abx + aby * aby;
  double t = len2 == 0 ? 0 : (apx * abx + apy * aby) / len2;
  t = t.clamp(0.0, 1.0).toDouble();
  final double qx = ax + abx * t;
  final double qy = ay + aby * t;
  final double dx = px - qx;
  final double dy = py - qy;
  return math.sqrt(dx * dx + dy * dy);
}
