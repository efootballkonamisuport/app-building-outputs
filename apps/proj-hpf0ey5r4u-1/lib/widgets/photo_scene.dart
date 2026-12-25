import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Painted "photo" used across the app. It combines a three-stop gradient,
/// light geometry, an emoji subject and a fine grain so every card feels like
/// a small poster without using binary assets.
class PhotoScene extends StatelessWidget {
  const PhotoScene({
    super.key,
    required this.emoji,
    required this.paletteIndex,
    this.tag,
    this.showWatermark = true,
    this.emojiScale = 0.38,
    this.emojiAlignment = Alignment.center,
    this.bottomScrim = false,
    this.topScrim = false,
  });

  final String emoji;
  final int paletteIndex;
  final String? tag;
  final bool showWatermark;
  final double emojiScale;
  final Alignment emojiAlignment;
  final bool bottomScrim;
  final bool topScrim;

  static const _rotations = [-0.06, 0.05, 0.0, -0.045, 0.035, 0.05];

  @override
  Widget build(BuildContext context) {
    final colors = kScenePalettes[paletteIndex % kScenePalettes.length];
    final rotation = _rotations[paletteIndex % _rotations.length];
    return LayoutBuilder(
      builder: (context, constraints) {
        final shortest = math.min(constraints.maxWidth, constraints.maxHeight);
        return Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: colors,
                  stops: const [0.0, 0.56, 1.0],
                ),
              ),
            ),
            CustomPaint(
              painter: SceneBackdropPainter(
                colors: colors,
                seed: paletteIndex + 3,
              ),
            ),
            Align(
              alignment: emojiAlignment,
              child: Transform.rotate(
                angle: rotation,
                child: Text(
                  emoji,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontSize: shortest * emojiScale,
                    height: 1.0,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: shortest * 0.08,
                        offset: Offset(0, shortest * 0.035),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (topScrim)
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x99000000),
                      Color(0x22000000),
                      Color(0x00000000),
                    ],
                    stops: [0.0, 0.16, 0.32],
                  ),
                ),
              ),
            if (bottomScrim)
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x00000000),
                      Color(0x33000000),
                      Color(0xD9000000),
                    ],
                    stops: [0.42, 0.66, 1.0],
                  ),
                ),
              ),
            if (tag != null)
              PositionedDirectional(
                top: 12,
                start: 12,
                child: _SceneTag(label: tag!),
              ),
            if (showWatermark)
              PositionedDirectional(
                bottom: 12,
                end: 14,
                child: Text(
                  'LENSFLOW',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.74),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.4,
                    height: 1.0,
                    shadows: const [
                      Shadow(color: Color(0x55000000), blurRadius: 6),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SceneTag extends StatelessWidget {
  const _SceneTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xF5FFF8EE),
        borderRadius: BorderRadius.circular(99),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.camera_alt_rounded,
            size: 14,
            color: Color(0xFF1B1520),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            maxLines: 1,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: const Color(0xFF1B1520),
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class SceneBackdropPainter extends CustomPainter {
  const SceneBackdropPainter({required this.colors, required this.seed});

  final List<Color> colors;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final shortest = math.min(w, h);
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    // Warm haze from the light source.
    final hazeCenter = Offset(w * 0.74, h * 0.2);
    final hazeRect = Rect.fromCircle(center: hazeCenter, radius: w * 0.62);
    canvas.drawCircle(
      hazeCenter,
      w * 0.62,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.34),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(hazeRect),
    );

    // Sun / moon disc with an orbit ring.
    canvas.drawCircle(
      hazeCenter,
      shortest * 0.14,
      Paint()..color = Colors.white.withValues(alpha: 0.15),
    );
    canvas.drawCircle(
      hazeCenter,
      shortest * 0.14,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = Colors.white.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      hazeCenter,
      shortest * 0.215,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.14),
    );

    // Two soft horizon waves ground the composition.
    final backWave = Path()
      ..moveTo(0, h * 0.66)
      ..cubicTo(w * 0.24, h * 0.6, w * 0.34, h * 0.78, w * 0.58, h * 0.72)
      ..cubicTo(w * 0.78, h * 0.67, w * 0.9, h * 0.74, w, h * 0.7)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      backWave,
      Paint()..color = Colors.black.withValues(alpha: 0.14),
    );
    final frontWave = Path()
      ..moveTo(0, h * 0.83)
      ..cubicTo(w * 0.22, h * 0.76, w * 0.4, h * 0.92, w * 0.62, h * 0.85)
      ..cubicTo(w * 0.8, h * 0.8, w * 0.9, h * 0.86, w, h * 0.82)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      frontWave,
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );

    // Diagonal light shaft.
    final beam = Path()
      ..moveTo(w * 0.08, 0)
      ..lineTo(w * 0.32, 0)
      ..lineTo(w * 0.02, h * 0.78)
      ..lineTo(-w * 0.14, h * 0.78)
      ..close();
    canvas.drawPath(
      beam,
      Paint()..color = Colors.white.withValues(alpha: 0.055),
    );

    // A loose lens arc.
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.5
      ..color = Colors.white.withValues(alpha: 0.18);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w * 0.12, h * 0.46), radius: w * 0.34),
      -1.1,
      1.9,
      false,
      arcPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w * 0.12, h * 0.46), radius: w * 0.42),
      -0.8,
      1.5,
      false,
      arcPaint..color = Colors.white.withValues(alpha: 0.1),
    );

    // Deterministic film grain.
    var state = (seed * 7919 + 104729) & 0x7fffffff;
    final grainPaint = Paint();
    for (var i = 0; i < 90; i++) {
      state = (state * 1103515245 + 12345) & 0x7fffffff;
      final x = (state % 10000) / 10000 * w;
      state = (state * 1103515245 + 12345) & 0x7fffffff;
      final y = (state % 10000) / 10000 * h;
      state = (state * 1103515245 + 12345) & 0x7fffffff;
      final radius = 0.6 + (state % 100) / 100 * 1.1;
      grainPaint.color = Colors.white.withValues(
        alpha: 0.05 + (state % 60) / 60 * 0.08,
      );
      canvas.drawCircle(Offset(x, y), radius, grainPaint);
    }

    // Corner crop marks, like a contact sheet.
    final mark = Paint()
      ..color = Colors.white.withValues(alpha: 0.34)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    final inset = shortest * 0.055;
    const arm = 10.0;
    canvas.drawLine(Offset(inset, inset), Offset(inset + arm, inset), mark);
    canvas.drawLine(Offset(inset, inset), Offset(inset, inset + arm), mark);
    canvas.drawLine(
      Offset(w - inset, h - inset),
      Offset(w - inset - arm, h - inset),
      mark,
    );
    canvas.drawLine(
      Offset(w - inset, h - inset),
      Offset(w - inset, h - inset - arm),
      mark,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SceneBackdropPainter oldDelegate) =>
      oldDelegate.seed != seed || oldDelegate.colors != colors;
}
