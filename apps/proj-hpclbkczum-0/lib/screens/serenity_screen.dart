import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

enum _BreathPhase {
  inhale('شهيق'),
  hold('تمهّل'),
  exhale('زفير');

  const _BreathPhase(this.label);

  final String label;
}

class SerenityScreen extends StatefulWidget {
  const SerenityScreen({super.key, required this.onOpenGuidance});

  final VoidCallback onOpenGuidance;

  @override
  State<SerenityScreen> createState() => _SerenityScreenState();
}

class _SerenityScreenState extends State<SerenityScreen>
    with SingleTickerProviderStateMixin {
  static const int _totalCycles = 3;
  static const int _cycleSeconds = 12;
  static const int _sessionSeconds = _totalCycles * _cycleSeconds;

  late final AnimationController _controller;
  bool _running = false;
  bool _finished = false;
  _BreathPhase? _lastPhase;
  int _lastCycle = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _cycleSeconds * _totalCycles),
    );
    _controller.addListener(_onTick);
    _controller.addStatusListener(_onStatus);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTick);
    _controller.removeStatusListener(_onStatus);
    _controller.dispose();
    super.dispose();
  }

  double get _scaled => _controller.value * _totalCycles;

  int get _cycleIndex => math.min(_totalCycles - 1, _scaled.floor());

  double get _cycleProgress {
    final wrapped = _scaled - _scaled.floor();
    return wrapped.clamp(0.0, 1.0).toDouble();
  }

  _BreathPhase _phaseFor(double progress) {
    if (progress < 1 / 3) {
      return _BreathPhase.inhale;
    }
    if (progress < 1 / 2) {
      return _BreathPhase.hold;
    }
    return _BreathPhase.exhale;
  }

  double _unit(double value) => value.clamp(0.0, 1.0).toDouble();

  double _circleScale(_BreathPhase phase, double progress) {
    const minScale = 0.78;
    return switch (phase) {
      _BreathPhase.inhale =>
        minScale +
            (1 - minScale) *
                Curves.easeInOut.transform(_unit(progress / (1 / 3))),
      _BreathPhase.hold => 1.0,
      _BreathPhase.exhale =>
        1.0 -
            (1 - minScale) *
                Curves.easeInOut.transform(_unit((progress - 0.5) / 0.5)),
    };
  }

  int _secondsLeftInPhase(_BreathPhase phase, double progress) {
    final (total, elapsed) = switch (phase) {
      _BreathPhase.inhale => (4, (progress / (1 / 3)) * 4),
      _BreathPhase.hold => (2, ((progress - 1 / 3) / (1 / 6)) * 2),
      _BreathPhase.exhale => (6, ((progress - 0.5) / 0.5) * 6),
    };
    return math.max(1, (total - elapsed).ceil());
  }

  void _onTick() {
    if (!_running) {
      return;
    }
    final phase = _phaseFor(_cycleProgress);
    final cycle = _cycleIndex;
    if (phase != _lastPhase || cycle != _lastCycle) {
      if (_lastPhase != null) {
        switch (phase) {
          case _BreathPhase.inhale:
            HapticFeedback.lightImpact();
          case _BreathPhase.hold:
            HapticFeedback.selectionClick();
          case _BreathPhase.exhale:
            HapticFeedback.lightImpact();
        }
      }
      _lastPhase = phase;
      _lastCycle = cycle;
    }
    setState(() {});
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _running) {
      setState(() {
        _running = false;
        _finished = true;
        _lastPhase = null;
      });
      HapticFeedback.mediumImpact();
      AppScope.read(context).recordCalmSession();
    }
  }

  void _start() {
    HapticFeedback.mediumImpact();
    _lastPhase = _BreathPhase.inhale;
    _lastCycle = 0;
    setState(() {
      _running = true;
      _finished = false;
    });
    _controller.forward(from: 0);
  }

  void _stop() {
    _controller.stop();
    _controller.value = 0;
    HapticFeedback.selectionClick();
    setState(() {
      _running = false;
      _finished = false;
      _lastPhase = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = context.scheme;
    final texts = context.texts;

    return CustomScrollView(
      key: const PageStorageKey<String>('serenity-scroll'),
      slivers: [
        const SliverAppBar.medium(
          automaticallyImplyLeading: false,
          title: Text('سكينة'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                'خذ نفساً يشبهك',
                style: texts.headlineSmall?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'هادئاً، على مهل. ثلاث أنفاس تكفي لتعيدك إلى نفسك.',
                style: texts.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final phase = _running ? _phaseFor(_cycleProgress) : null;
                    final progress = _cycleProgress;
                    final scale = _running && phase != null
                        ? _circleScale(phase, progress)
                        : (_finished ? 0.9 : 0.84);
                    final phaseSeconds = _running && phase != null
                        ? _secondsLeftInPhase(phase, progress)
                        : null;
                    final secondsLeft = math.max(
                      0,
                      (_sessionSeconds * (1 - _controller.value)).ceil(),
                    );
                    final shownProgress = _finished ? 1.0 : _controller.value;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: 252,
                          child: Center(
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 244,
                                  height: 244,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: scheme.primary.withValues(
                                        alpha: 0.14,
                                      ),
                                      width: 2,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 224,
                                  height: 224,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: scheme.primary.withValues(
                                      alpha: 0.06,
                                    ),
                                  ),
                                ),
                                Transform.scale(
                                  scale: scale,
                                  child: Container(
                                    width: 204,
                                    height: 204,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: scheme.primaryContainer,
                                      border: Border.all(
                                        color: scheme.primary.withValues(
                                          alpha: 0.26,
                                        ),
                                        width: 2,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: _BreathCenter(
                                          phase: phase,
                                          finished: _finished,
                                          seconds: phaseSeconds,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        LinearProgressIndicator(
                          value: shownProgress,
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(8),
                          backgroundColor: scheme.surfaceContainerHighest,
                          color: scheme.primary,
                          semanticsLabel: 'تقدم جلسة التنفس',
                        ),
                        const SizedBox(height: 12),
                        _BreathStatus(
                          running: _running,
                          finished: _finished,
                          cycle: _cycleIndex + 1,
                          secondsLeft: secondsLeft,
                        ),
                        const SizedBox(height: 16),
                        if (_running)
                          OutlinedButton.icon(
                            onPressed: _stop,
                            icon: const Icon(Icons.stop_circle_outlined),
                            label: const Text('أنهِ الجلسة بهدوء'),
                          )
                        else
                          FilledButton.icon(
                            onPressed: _start,
                            icon: Icon(
                              _finished
                                  ? Icons.replay_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                            label: Text(
                              _finished ? 'أعد الجلسة' : 'ابدأ جلسة هدوء',
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.spa_rounded,
                      value: toArabicDigits(state.calmSessions),
                      label: 'جلسات هدوء',
                      container: scheme.primaryContainer,
                      onContainer: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.air_rounded,
                      value: toArabicDigits(state.calmBreaths),
                      label: 'أنفاس كاملة',
                      container: scheme.secondaryContainer,
                      onContainer: scheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.pause_circle_outline_rounded,
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'قبل أن ترد',
                                style: texts.titleMedium?.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'لست مضطراً للرد الآن. خذ نفساً، ثم اختر كلمة تحفظ كرامتك ولا تجرحك.',
                                style: texts.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: widget.onOpenGuidance,
                        icon: const Icon(Icons.explore_rounded),
                        label: const Text('افتح بوصلة الناس'),
                      ),
                    ),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _BreathCenter extends StatelessWidget {
  const _BreathCenter({
    required this.phase,
    required this.finished,
    required this.seconds,
  });

  final _BreathPhase? phase;
  final bool finished;
  final int? seconds;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final texts = context.texts;
    if (phase != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            phase!.label,
            style: texts.titleLarge?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            toArabicDigits(seconds ?? 0),
            style: texts.displaySmall?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w800,
              height: 1.05,
            ),
          ),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          finished ? Icons.spa_rounded : Icons.air_rounded,
          size: 34,
          color: scheme.onPrimaryContainer,
        ),
        const SizedBox(height: 8),
        Text(
          finished ? 'سكينة' : 'خذ نفساً',
          style: texts.titleLarge?.copyWith(
            color: scheme.onPrimaryContainer,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _BreathStatus extends StatelessWidget {
  const _BreathStatus({
    required this.running,
    required this.finished,
    required this.cycle,
    required this.secondsLeft,
  });

  final bool running;
  final bool finished;
  final int cycle;
  final int secondsLeft;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final texts = context.texts;
    final style = texts.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    if (running) {
      return Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 4,
        children: [
          Text(
            'الدورة ${toArabicDigits(cycle)} من ${toArabicDigits(_SerenityScreenState._totalCycles)}',
            style: style?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text('تبقّى ${toArabicDigits(secondsLeft)} ثانية', style: style),
        ],
      );
    }
    return Text(
      finished
          ? 'اكتملت الجلسة. خذ لحظتك بهدوء.'
          : 'ثلاث أنفاس: شهيق ٤، تمهّل ٢، زفير ٦.',
      textAlign: TextAlign.center,
      style: style,
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.container,
    required this.onContainer,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color container;
  final Color onContainer;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: container,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: onContainer),
          const SizedBox(height: 10),
          Text(
            value,
            style: texts.headlineMedium?.copyWith(
              color: onContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: texts.labelMedium?.copyWith(
              color: onContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
