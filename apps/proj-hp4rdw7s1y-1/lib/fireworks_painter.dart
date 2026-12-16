import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'fireworks_engine.dart';

class FireworksPainter extends CustomPainter {
  FireworksPainter({
    required this.engine,
    required this.sky,
    required this.isDark,
    required Listenable repaint,
  })  : _stars = _buildStars(),
        super(repaint: repaint);

  final FireworksEngine engine;
  final SkyPalette sky;
  final bool isDark;
  final List<_Star> _stars;

  static List<_Star> _buildStars() {
    final random = math.Random(11);
    return List<_Star>.generate(58, (_) {
      final phase = random.nextDouble() * math.pi * 2;
      return _Star(
        x: random.nextDouble(),
        y: random.nextDouble() * 0.88,
        radius: 0.9 + random.nextDouble() * 1.7,
        phase: phase,
        speed: 1.1 + random.nextDouble() * 1.6,
        brightness: 0.45 + random.nextDouble() * 0.55,
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final unit = (size.shortestSide / 400).clamp(0.7, 1.6).toDouble();

    _paintSky(canvas, rect, size);

    final starPaint = Paint();
    for (final star in _stars) {
      final twinkle = 0.62 + 0.38 * math.sin(engine.time * star.speed + star.phase);
      final alpha = (sky.starOpacity * star.brightness * twinkle).clamp(0.0, 1.0);
      starPaint.color = sky.starColor.withValues(alpha: alpha);
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.radius * unit,
        starPaint,
      );
    }

    for (final flash in engine.flashes) {
      _paintFlash(canvas, flash);
    }

    final glowPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5);
    final corePaint = Paint()..strokeCap = StrokeCap.round;
    final headPaint = Paint();

    for (final particle in engine.particles) {
      _paintParticle(canvas, particle, glowPaint, corePaint, headPaint);
    }
    for (final spark in engine.sparks) {
      _paintParticle(canvas, spark, glowPaint, corePaint, headPaint);
    }
    for (final rocket in engine.rockets) {
      _paintRocket(canvas, rocket, glowPaint, corePaint);
    }
  }

  void _paintSky(Canvas canvas, Rect rect, Size size) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: sky.gradient,
          stops: const [0.0, 0.55, 1.0],
        ).createShader(rect),
    );

    final glowCenter = Offset(size.width * 0.5, size.height * 1.04);
    final glowRadius = size.width * 0.9;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            sky.horizonGlow.withValues(alpha: isDark ? 0.4 : 0.55),
            sky.horizonGlow.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius)),
    );
  }

  void _paintFlash(Canvas canvas, BurstFlash flash) {
    final t = flash.progress;
    final eased = 1 - math.pow(1 - t, 3).toDouble();
    final radius = flash.maxRadius * (0.35 + 0.65 * eased);
    final fade = (1 - t).clamp(0.0, 1.0);

    canvas.drawCircle(
      flash.position,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            flash.color.withValues(alpha: (0.5 * fade).clamp(0.0, 1.0)),
            flash.color.withValues(alpha: (0.18 * fade).clamp(0.0, 1.0)),
            flash.color.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: flash.position, radius: radius)),
    );

    canvas.drawCircle(
      flash.position,
      radius * 0.86,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = flash.color.withValues(alpha: (0.22 * fade).clamp(0.0, 1.0)),
    );
  }

  void _paintParticle(
    Canvas canvas,
    FireworkParticle particle,
    Paint glowPaint,
    Paint corePaint,
    Paint headPaint,
  ) {
    final ratio = particle.lifeRatio;
    var alpha = math.pow(ratio, particle.fade).toDouble();
    if (particle.twinkle != 0) {
      alpha *= 0.78 + 0.22 * math.sin(engine.time * 9 + particle.twinkle);
    }
    if (alpha <= 0.01) return;
    final clampedAlpha = alpha.clamp(0.0, 1.0);
    final tail = particle.position - particle.velocity * 0.05;

    glowPaint
      ..color = particle.color.withValues(alpha: (clampedAlpha * 0.38).clamp(0.0, 1.0))
      ..strokeWidth = particle.size * 3.4;
    canvas.drawLine(tail, particle.position, glowPaint);

    corePaint
      ..color = particle.color.withValues(alpha: clampedAlpha)
      ..strokeWidth = particle.size;
    canvas.drawLine(tail, particle.position, corePaint);

    if (particle.size >= 2.5 && ratio > 0.55) {
      final headAlpha = (((ratio - 0.55) / 0.45) * clampedAlpha * 0.85).clamp(0.0, 1.0);
      headPaint.color =
          Color.lerp(particle.color, const Color(0xFFFFFFFF), 0.78)!.withValues(alpha: headAlpha);
      canvas.drawCircle(particle.position, particle.size * 0.85, headPaint);
    }
  }

  void _paintRocket(Canvas canvas, Rocket rocket, Paint glowPaint, Paint corePaint) {
    final direction = rocket.position - rocket.previousPosition;
    final tail = rocket.position - direction * 4.0;
    final glowColor = Color.lerp(rocket.color, const Color(0xFFFFFFFF), 0.45)!;

    glowPaint
      ..color = glowColor.withValues(alpha: 0.55)
      ..strokeWidth = 4.2 * rocket.scale;
    canvas.drawLine(tail, rocket.position, glowPaint);

    corePaint
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.95)
      ..strokeWidth = 2.1 * rocket.scale;
    canvas.drawLine(tail, rocket.position, corePaint);
  }

  @override
  bool shouldRepaint(covariant FireworksPainter oldDelegate) {
    return oldDelegate.engine != engine ||
        oldDelegate.sky != sky ||
        oldDelegate.isDark != isDark;
  }
}

class _Star {
  const _Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.phase,
    required this.speed,
    required this.brightness,
  });

  final double x;
  final double y;
  final double radius;
  final double phase;
  final double speed;
  final double brightness;
}
