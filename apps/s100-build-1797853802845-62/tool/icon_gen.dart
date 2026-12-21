import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

final img.ColorRgba8 _bgDeep = img.ColorRgba8(43, 74, 61, 255);
final img.ColorRgba8 _bgTone = img.ColorRgba8(58, 95, 79, 255);
final img.ColorRgba8 _bgDark = img.ColorRgba8(35, 61, 51, 255);
final img.ColorRgba8 _cream = img.ColorRgba8(244, 239, 226, 255);
final img.ColorRgba8 _accent = img.ColorRgba8(242, 193, 78, 255);
final img.ColorRgba8 _clear = img.ColorRgba8(0, 0, 0, 0);

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <display_name> <style>');
    exitCode = 1;
    return;
  }

  final String displayName = args[0];
  final String style = args[1];

  final Directory outDir = Directory('assets/icon');
  if (!outDir.existsSync()) {
    outDir.createSync(recursive: true);
  }

  final img.Image opaque = _render(withBackground: true);
  final img.Image foreground = _render(withBackground: false);

  final File opaqueFile = File('${outDir.path}/app_icon.png');
  final File foregroundFile =
      File('${outDir.path}/app_icon_foreground.png');

  opaqueFile.writeAsBytesSync(img.encodePng(opaque));
  foregroundFile.writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated ${opaqueFile.path} and ${foregroundFile.path} '
    'for "$displayName" ($style).',
  );
}

img.Image _render({required bool withBackground}) {
  final img.Image canvas = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );

  img.fill(canvas, color: withBackground ? _bgDeep : _clear);

  if (withBackground) {
    img.fillCircle(
      canvas,
      x: 872,
      y: 152,
      radius: 204,
      color: _bgTone,
      antialias: true,
    );
    img.fillCircle(
      canvas,
      x: 136,
      y: 896,
      radius: 224,
      color: _bgDark,
      antialias: true,
    );
  }

  const int centerX = 512;
  const int centerY = 512;
  const int outerRadius = 292;
  const int ringWidth = 44;
  const int innerRadius = outerRadius - ringWidth;

  // Daily ring: outer disc, then punch the middle back out.
  img.fillCircle(
    canvas,
    x: centerX,
    y: centerY,
    radius: outerRadius,
    color: _cream,
    antialias: true,
  );
  if (withBackground) {
    img.fillCircle(
      canvas,
      x: centerX,
      y: centerY,
      radius: innerRadius,
      color: _bgDeep,
      antialias: true,
    );
  } else {
    _punchHole(canvas, centerX, centerY, innerRadius);
  }

  // Check mark built from a chain of overlapping round stamps.
  const int ax = 380;
  const int ay = 520;
  const int bx = 475;
  const int by = 625;
  const int cx = 665;
  const int cy = 410;
  const int strokeRadius = 31;

  _stroke(canvas, ax, ay, bx, by, strokeRadius);
  _stroke(canvas, bx, by, cx, cy, strokeRadius);

  // Warm accent dot resting on the ring, inside the adaptive safe zone.
  img.fillCircle(
    canvas,
    x: 748,
    y: 332,
    radius: 32,
    color: _accent,
    antialias: true,
  );

  return canvas;
}

/// Clears the middle of the ring on a transparent canvas, keeping a soft
/// antialiased inner edge.
void _punchHole(img.Image canvas, int cx, int cy, int radius) {
  final int limit = radius + 2;
  for (int y = cy - limit; y <= cy + limit; y++) {
    for (int x = cx - limit; x <= cx + limit; x++) {
      if (x < 0 || y < 0 || x >= canvas.width || y >= canvas.height) {
        continue;
      }
      final double dx = (x - cx).toDouble();
      final double dy = (y - cy).toDouble();
      final double distance = math.sqrt(dx * dx + dy * dy);
      if (distance > radius + 1.5) {
        continue;
      }
      final double coverage =
          (distance - (radius - 0.5)).clamp(0.0, 1.0).toDouble();
      if (coverage <= 0) {
        canvas.setPixelRgba(x, y, 0, 0, 0, 0);
      } else {
        canvas.setPixelRgba(x, y, 244, 239, 226, (coverage * 255).round());
      }
    }
  }
}

/// Paints a thick round-capped segment by stamping filled circles along it,
/// which avoids the scanline gaps a wide rotated line can leave behind.
void _stroke(
  img.Image canvas,
  int x1,
  int y1,
  int x2,
  int y2,
  int radius,
) {
  final double dx = (x2 - x1).toDouble();
  final double dy = (y2 - y1).toDouble();
  final double length = math.sqrt(dx * dx + dy * dy);
  final int steps = math.max(1, (length / (radius * 0.3)).ceil());
  for (int i = 0; i <= steps; i++) {
    final double t = i / steps;
    img.fillCircle(
      canvas,
      x: (x1 + dx * t).round(),
      y: (y1 + dy * t).round(),
      radius: radius,
      color: _cream,
      antialias: true,
    );
  }
}
