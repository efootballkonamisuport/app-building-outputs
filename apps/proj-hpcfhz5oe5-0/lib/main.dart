import 'dart:async';

import 'package:flutter/material.dart';

import 'screens/habit_shell.dart';
import 'state/habit_controller.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const HabitTrackerApp());
}

class HabitTrackerApp extends StatefulWidget {
  const HabitTrackerApp({super.key});

  @override
  State<HabitTrackerApp> createState() => _HabitTrackerAppState();
}

class _HabitTrackerAppState extends State<HabitTrackerApp> {
  late final HabitController _controller;

  @override
  void initState() {
    super.initState();
    _controller = HabitController();
    unawaited(_controller.load());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Habit Tracker',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _controller.themeMode,
          builder: (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
          home: _AppGate(controller: _controller),
        );
      },
    );
  }
}

class _AppGate extends StatelessWidget {
  const _AppGate({required this.controller});

  final HabitController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        if (controller.isLoading) {
          return const _LoadingScreen();
        }
        if (controller.loadError != null) {
          return _ErrorScreen(
            onRetry: () {
              unawaited(controller.load());
            },
            onReset: () {
              unawaited(controller.resetHabitData());
            },
          );
        }
        return HabitShell(controller: controller);
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Semantics(
          label: 'جارٍ تجهيز عاداتك',
          child: ExcludeSemantics(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      _SkeletonBox(width: 112, height: 34, radius: 12, color: scheme.surfaceContainerHighest),
                      const Spacer(),
                      _SkeletonBox(width: 48, height: 48, radius: 24, color: scheme.surfaceContainerHigh),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _SkeletonBox(width: 176, height: 16, radius: 8, color: scheme.surfaceContainerHigh),
                  const SizedBox(height: 24),
                  _SkeletonBox(width: double.infinity, height: 188, radius: 28, color: scheme.surfaceContainerHigh),
                  const SizedBox(height: 20),
                  _SkeletonBox(width: double.infinity, height: 104, radius: 24, color: scheme.surfaceContainerLow),
                  const SizedBox(height: 26),
                  Row(
                    children: <Widget>[
                      _SkeletonBox(width: 104, height: 20, radius: 8, color: scheme.surfaceContainerHigh),
                      const Spacer(),
                      _SkeletonBox(width: 54, height: 26, radius: 12, color: scheme.surfaceContainerHigh),
                    ],
                  ),
                  const SizedBox(height: 14),
                  for (var index = 0; index < 3; index++) ...<Widget>[
                    _SkeletonBox(width: double.infinity, height: 76, radius: 20, color: scheme.surfaceContainerLow),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.width,
    required this.height,
    required this.radius,
    required this.color,
  });

  final double width;
  final double height;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen({required this.onRetry, required this.onReset});

  final VoidCallback onRetry;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.sync_problem_rounded,
                    size: 42,
                    color: scheme.onErrorContainer,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'تعذّر تحميل بياناتك',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(color: scheme.onSurface),
                ),
                const SizedBox(height: 10),
                Text(
                  'حدث خطأ غير متوقع أثناء قراءة البيانات المحفوظة على جهازك. حاول مرة أخرى، أو ابدأ من جديد.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('إعادة المحاولة'),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: onReset,
                  child: const Text('بدء بيانات جديدة'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
