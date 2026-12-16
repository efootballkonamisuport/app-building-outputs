import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'app_theme.dart';
import 'fireworks_engine.dart';
import 'fireworks_painter.dart';

class FireworksScreen extends StatefulWidget {
  const FireworksScreen({super.key});

  @override
  State<FireworksScreen> createState() => _FireworksScreenState();
}

class _FireworksScreenState extends State<FireworksScreen>
    with SingleTickerProviderStateMixin {
  final FireworksEngine _engine = FireworksEngine();
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);

  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;
  Timer? _autoTimer;
  bool _autoShow = false;
  Size _skySize = Size.zero;
  int _count = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastElapsed).inMicroseconds / Duration.microsecondsPerSecond;
    _lastElapsed = elapsed;
    if (dt <= 0) return;
    _engine.update(dt);
    _frame.value++;
    if (_engine.isIdle) {
      _ticker.stop();
      _lastElapsed = Duration.zero;
    }
  }

  void _ensureTicking() {
    if (_ticker.isActive) return;
    _lastElapsed = Duration.zero;
    _ticker.start();
  }

  void _launch({Offset? target, bool haptic = true}) {
    if (!mounted || _skySize.isEmpty) return;
    final sky = skyPaletteFor(Theme.of(context).brightness);
    final launched = _engine.launch(
      size: _skySize,
      palette: sky.fireworkColors,
      target: target,
    );
    if (!launched) return;
    _ensureTicking();
    if (haptic) HapticFeedback.lightImpact();
    setState(() => _count = _engine.launched);
  }

  void _toggleAutoShow() {
    final next = !_autoShow;
    setState(() => _autoShow = next);
    _autoTimer?.cancel();
    _autoTimer = null;
    HapticFeedback.selectionClick();
    if (next) {
      _launch();
      _autoTimer = Timer.periodic(const Duration(milliseconds: 680), (_) {
        if (mounted) _launch(haptic: false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final sky = skyPaletteFor(theme.brightness);

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.celebration_rounded, size: 26, color: scheme.primary),
              const SizedBox(width: 8),
              const Text('Fireworks Fun'),
            ],
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      _skySize = constraints.biggest;
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          Semantics(
                            button: true,
                            label: 'سماء الألعاب النارية. اضغط لإطلاق مفرقعة',
                            onTap: _launch,
                            child: GestureDetector(
                              key: const Key('fireworks-sky'),
                              behavior: HitTestBehavior.opaque,
                              onTapDown: (details) => _launch(target: details.localPosition),
                              child: CustomPaint(
                                painter: FireworksPainter(
                                  engine: _engine,
                                  sky: sky,
                                  isDark: isDark,
                                  repaint: _frame,
                                ),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ),
                          if (_count == 0)
                            Positioned(
                              top: 16,
                              left: 16,
                              right: 16,
                              child: IgnorePointer(
                                child: _HintBanner(sky: sky),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.icon(
                      onPressed: _launch,
                      icon: const Icon(Icons.celebration_rounded, size: 22),
                      label: const Text('أطلق مفرقعة'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _toggleAutoShow,
                      icon: Icon(
                        _autoShow
                            ? Icons.pause_circle_outline_rounded
                            : Icons.play_circle_outline_rounded,
                        size: 22,
                      ),
                      label: Text(_autoShow ? 'إيقاف تلقائي' : 'عرض تلقائي'),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 16,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _MetaLabel(
                          icon: Icons.auto_awesome_rounded,
                          label: 'المفرقعات: $_count',
                        ),
                        const _MetaLabel(
                          icon: Icons.brightness_auto_rounded,
                          label: 'الوضع الليلي تلقائي',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HintBanner extends StatelessWidget {
  const _HintBanner({required this.sky});

  final SkyPalette sky;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: sky.hintSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.touch_app_rounded, size: 20, color: sky.hintIcon),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'اضغط على السماء لإطلاق أول مفرقعة',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: sky.hintForeground,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaLabel extends StatelessWidget {
  const _MetaLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: scheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
        ),
      ],
    );
  }
}
