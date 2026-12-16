import 'dart:math' as math;
import 'dart:ui';

enum FireworkStyle { peony, ring, willow, chrysanthemum }

class FireworkParticle {
  FireworkParticle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.life,
    required this.size,
    required this.drag,
    required this.gravity,
    required this.fade,
    this.twinkle = 0,
  }) : maxLife = life;

  Offset position;
  Offset velocity;
  final Color color;
  double life;
  final double maxLife;
  final double size;
  final double drag;
  final double gravity;
  final double fade;
  final double twinkle;

  double get lifeRatio => (life / maxLife).clamp(0.0, 1.0);
}

class Rocket {
  Rocket({
    required this.start,
    required this.control,
    required this.target,
    required this.color,
    required this.style,
    required this.scale,
    required this.duration,
  })  : position = start,
        previousPosition = start;

  final Offset start;
  final Offset control;
  final Offset target;
  final Color color;
  final FireworkStyle style;
  final double scale;
  final double duration;

  double elapsed = 0;
  Offset position;
  Offset previousPosition;
  double sparkClock = 0;

  double get progress => (elapsed / duration).clamp(0.0, 1.0);
}

class BurstFlash {
  BurstFlash({
    required this.position,
    required this.color,
    required this.maxRadius,
  });

  final Offset position;
  final Color color;
  final double maxRadius;
  double age = 0;

  static const double duration = 0.38;

  double get progress => (age / duration).clamp(0.0, 1.0);
}

class FireworksEngine {
  FireworksEngine({math.Random? random}) : _random = random ?? math.Random(20241216);

  final math.Random _random;

  final List<Rocket> rockets = [];
  final List<FireworkParticle> particles = [];
  final List<FireworkParticle> sparks = [];
  final List<BurstFlash> flashes = [];

  double time = 0;
  int launched = 0;

  static const int _maxParticles = 1100;
  static const int _maxRockets = 5;

  bool get isIdle =>
      rockets.isEmpty &&
      particles.isEmpty &&
      sparks.isEmpty &&
      flashes.isEmpty;

  bool get hasLiveRockets => rockets.isNotEmpty;

  FireworkStyle _pickStyle() {
    const weighted = [
      FireworkStyle.peony,
      FireworkStyle.peony,
      FireworkStyle.chrysanthemum,
      FireworkStyle.chrysanthemum,
      FireworkStyle.willow,
      FireworkStyle.ring,
    ];
    return weighted[_random.nextInt(weighted.length)];
  }

  Offset randomTarget(Size size) {
    final marginX = size.width * 0.2;
    return Offset(
      marginX + _random.nextDouble() * (size.width - marginX * 2),
      size.height * (0.14 + _random.nextDouble() * 0.38),
    );
  }

  bool launch({
    required Size size,
    required List<Color> palette,
    Offset? target,
  }) {
    if (size.isEmpty || palette.isEmpty) return false;
    if (rockets.length >= _maxRockets) return false;

    final scale = (size.shortestSide / 400).clamp(0.7, 1.6).toDouble();
    final aim = target == null
        ? randomTarget(size)
        : Offset(
            target.dx.clamp(size.width * 0.16, size.width * 0.84).toDouble(),
            target.dy.clamp(size.height * 0.12, size.height * 0.58).toDouble(),
          );
    final start = Offset(
      size.width * (0.5 + (_random.nextDouble() - 0.5) * 0.34),
      size.height + 12,
    );
    final control = Offset(
      (start.dx + aim.dx) / 2 +
          (_random.nextDouble() - 0.5) * size.width * 0.14,
      math.min(start.dy, aim.dy) - size.height * (0.06 + _random.nextDouble() * 0.08),
    );
    final distance = (aim - start).distance;
    final duration =
        (0.55 + (distance / size.longestSide) * 0.35).clamp(0.55, 1.05).toDouble();

    rockets.add(
      Rocket(
        start: start,
        control: control,
        target: aim,
        color: palette[_random.nextInt(palette.length)],
        style: _pickStyle(),
        scale: scale,
        duration: duration,
      ),
    );
    launched++;
    return true;
  }

  void update(double dt) {
    if (dt <= 0) return;
    final step = math.min(dt, 1 / 30);
    time += step;

    for (var i = rockets.length - 1; i >= 0; i--) {
      final rocket = rockets[i];
      rocket.elapsed += step;
      rocket.previousPosition = rocket.position;
      final t = rocket.progress;
      final eased = 1 - math.pow(1 - t, 2).toDouble();
      rocket.position = _quadratic(rocket.start, rocket.control, rocket.target, eased);

      rocket.sparkClock += step;
      if (rocket.sparkClock >= 0.018 && t < 0.97) {
        rocket.sparkClock = 0;
        final jitterX = (_random.nextDouble() - 0.5) * 34 * rocket.scale;
        final jitterY = (18 + _random.nextDouble() * 46) * rocket.scale;
        sparks.add(
          FireworkParticle(
            position: rocket.position,
            velocity: Offset(jitterX, jitterY),
            color: Color.lerp(rocket.color, const Color(0xFFFFFFFF), 0.45)!,
            life: 0.34 + _random.nextDouble() * 0.28,
            size: 1.5 * rocket.scale,
            drag: 3.2,
            gravity: 34 * rocket.scale,
            fade: 1.4,
          ),
        );
      }

      if (t >= 1) {
        _explode(rocket);
        rockets.removeAt(i);
      }
    }

    _advance(particles, step);
    _advance(sparks, step);

    for (var i = flashes.length - 1; i >= 0; i--) {
      flashes[i].age += step;
      if (flashes[i].age >= BurstFlash.duration) flashes.removeAt(i);
    }
  }

  void _advance(List<FireworkParticle> list, double step) {
    for (var i = list.length - 1; i >= 0; i--) {
      final p = list[i];
      final damping = math.exp(-p.drag * step);
      p.velocity = p.velocity * damping + Offset(0, p.gravity * step);
      p.position += p.velocity * step;
      p.life -= step;
      if (p.life <= 0) list.removeAt(i);
    }
  }

  void _explode(Rocket rocket) {
    final center = rocket.target;
    final scale = rocket.scale;
    final style = rocket.style;
    final color = rocket.color;
    final accent = Color.lerp(color, const Color(0xFFFFFFFF), 0.62)!;

    flashes.add(
      BurstFlash(position: center, color: color, maxRadius: 92 * scale),
    );

    final int baseCount;
    switch (style) {
      case FireworkStyle.willow:
        baseCount = 66;
      case FireworkStyle.ring:
        baseCount = 84;
      case FireworkStyle.chrysanthemum:
        baseCount = 84;
      case FireworkStyle.peony:
        baseCount = 90;
    }
    final count = baseCount + _random.nextInt(14);

    for (var i = 0; i < count; i++) {
      final angle = (i / count) * math.pi * 2 + (_random.nextDouble() - 0.5) * 0.34;
      double speed;
      double life;
      double drag;
      double gravity;
      double size;
      switch (style) {
        case FireworkStyle.ring:
          final shell = switch (i % 3) { 0 => 242.0, 1 => 192.0, _ => 140.0 };
          speed = (shell + (_random.nextDouble() - 0.5) * 18) * scale;
          life = 1.5 + _random.nextDouble() * 0.5;
          drag = 1.7;
          gravity = 82;
          size = 2.9 * scale;
        case FireworkStyle.willow:
          speed = (125 + _random.nextDouble() * 150) * scale;
          life = 2.05 + _random.nextDouble() * 0.7;
          drag = 1.0;
          gravity = 208;
          size = 2.2 * scale;
        case FireworkStyle.peony:
          speed = (120 + 232 * math.sqrt(_random.nextDouble())) * scale;
          life = 1.5 + _random.nextDouble() * 0.55;
          drag = 1.72;
          gravity = 96;
          size = 2.9 * scale;
        case FireworkStyle.chrysanthemum:
          speed = (212 + _random.nextDouble() * 118) * scale;
          life = 1.8 + _random.nextDouble() * 0.55;
          drag = 1.58;
          gravity = 112;
          size = 2.6 * scale;
      }

      final inner = style == FireworkStyle.peony && i.isEven ||
          style == FireworkStyle.ring && i % 3 == 1;
      final particleColor = inner ? accent : color;
      particles.add(
        FireworkParticle(
          position: center,
          velocity: Offset(math.cos(angle), math.sin(angle)) * speed,
          color: particleColor,
          life: life,
          size: size,
          drag: drag,
          gravity: gravity * scale,
          fade: 1.35,
          twinkle: _random.nextDouble() * math.pi * 2,
        ),
      );
    }

    for (var i = 0; i < 18; i++) {
      final angle = _random.nextDouble() * math.pi * 2;
      final speed = (22 + _random.nextDouble() * 92) * scale;
      particles.add(
        FireworkParticle(
          position: center,
          velocity: Offset(math.cos(angle), math.sin(angle)) * speed,
          color: Color.lerp(color, const Color(0xFFFFF6DC), 0.72)!,
          life: 0.55 + _random.nextDouble() * 0.45,
          size: 3.4 * scale,
          drag: 3.0,
          gravity: 40 * scale,
          fade: 1.05,
        ),
      );
    }

    if (particles.length > _maxParticles) {
      particles.removeRange(0, particles.length - _maxParticles);
    }
    if (sparks.length > _maxParticles) {
      sparks.removeRange(0, sparks.length - _maxParticles);
    }
  }

  void clear() {
    rockets.clear();
    particles.clear();
    sparks.clear();
    flashes.clear();
  }

  static Offset _quadratic(Offset a, Offset b, Offset c, double t) {
    final u = 1 - t;
    return a * (u * u) + b * (2 * u * t) + c * (t * t);
  }
}
