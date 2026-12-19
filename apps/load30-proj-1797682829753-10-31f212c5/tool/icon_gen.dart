import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int size = 1024;

final img.ColorRgba8 deepTeal = img.ColorRgba8(0, 68, 62, 255);
final img.ColorRgba8 baseTeal = img.ColorRgba8(0, 84, 76, 255);
final img.ColorRgba8 midTeal = img.ColorRgba8(0, 106, 96, 255);
final img.ColorRgba8 mint = img.ColorRgba8(184, 230, 220, 255);
final img.ColorRgba8 white = img.ColorRgba8(255, 255, 255, 255);
final img.ColorRgba8 clear = img.ColorRgba8(0, 0, 0, 0);

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0] : 'Load Test 10';
  final style = args.length > 1 ? args[1] : 'modern';
  stdout.writeln('Generating icon for "$displayName" ($style)...');

  final background = img.Image(width: size, height: size, numChannels: 4);
  img.fill(background, color: baseTeal);
  _drawSymbol(background, withBackdrop: true);

  final foreground = img.Image(width: size, height: size, numChannels: 4);
  img.fill(foreground, color: clear);
  _drawSymbol(foreground, withBackdrop: false);

  final directory = Directory('assets/icon');
  if (!directory.existsSync()) {
    directory.createSync(recursive: true);
  }
  File('assets/icon/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln('Wrote assets/icon/app_icon.png and app_icon_foreground.png');
}

void _drawSymbol(img.Image canvas, {required bool withBackdrop}) {
  const center = size ~/ 2;

  if (withBackdrop) {
    img.fillCircle(
      canvas,
      x: center,
      y: center,
      radius: 468,
      color: deepTeal,
      antialias: true,
    );
    img.fillCircle(
      canvas,
      x: center,
      y: center,
      radius: 432,
      color: baseTeal,
      antialias: true,
    );
    img.fillCircle(
      canvas,
      x: center,
      y: center,
      radius: 376,
      color: midTeal,
      antialias: true,
    );
    // Small mint dots suggest checklist items flanking the badge.
    for (final dot in const <(double, double)>[
      (-0.72, -0.62),
      (0.74, -0.58),
    ]) {
      img.fillCircle(
        canvas,
        x: center + (dot.$1 * 368).round(),
        y: center + (dot.$2 * 368).round(),
        radius: 18,
        color: mint,
        antialias: true,
      );
    }
  }

  // Rounded badge: white disc, mint progress ring, white centre.
  img.fillCircle(
    canvas,
    x: center,
    y: center,
    radius: 310,
    color: white,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: center,
    y: center,
    radius: 270,
    color: mint,
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: center,
    y: center,
    radius: 246,
    color: white,
    antialias: true,
  );

  // Bold check mark, built from strokes with rounded caps.
  final p1 = _scaled(center, -84, 8);
  final p2 = _scaled(center, -27, 65);
  final p3 = _scaled(center, 96, -76);
  const thickness = 56;
  _stroke(canvas, p1, p2, thickness ~/ 2, deepTeal);
  _stroke(canvas, p2, p3, thickness ~/ 2, deepTeal);
}

/// Paints a round-capped capsule between two points.
void _stroke(
  img.Image canvas,
  (int, int) from,
  (int, int) to,
  int radius,
  img.Color color,
) {
  final dx = to.$1 - from.$1;
  final dy = to.$2 - from.$2;
  final length = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(1, (length / 2).round());
  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    img.fillCircle(
      canvas,
      x: (from.$1 + dx * t).round(),
      y: (from.$2 + dy * t).round(),
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}

(int, int) _scaled(int center, int dx, int dy) => (center + dx, center + dy);
