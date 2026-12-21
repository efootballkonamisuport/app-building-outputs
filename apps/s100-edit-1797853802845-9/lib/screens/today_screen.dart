import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_widgets.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
  });

  final HabitStore store;

  String _message() {
    if (store.isEmpty) {
      return 'Start with one small habit you can repeat each day.';
    }
    if (store.completedToday == store.totalHabits) {
      return 'Everything is checked off. Enjoy the rest of your day.';
    }
    if (store.completedToday == 0) {
      return 'A fresh day. Pick one small win to begin.';
    }
    return 'You are building momentum. Keep going at your own pace.';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return CustomScrollView(
      key: const PageStorageKey<String>('today-scroll'),
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('Stress 9'),
          actions: <Widget>[
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton.filledTonal(
                onPressed: () => showHabitEditor(context, store),
                icon: const Icon(Icons.add_rounded),
                tooltip: 'New habit',
              ),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              Text(
                formatFullDate(store.today),
                style: textTheme.titleSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _message(),
                style: textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              _TodayProgressCard(store: store),
              const SizedBox(height: 24),
              _ChecklistHeader(store: store),
              const SizedBox(height: 12),
              if (store.isEmpty)
                EmptyStateCard(
                  icon: Icons.checklist_rounded,
                  title: 'A fresh start',
                  message:
                      'Add a habit you want to repeat each day. It will show up here as your daily checklist.',
                  actionLabel: 'Create a habit',
                  onAction: () => showHabitEditor(context, store),
                )
              else ...<Widget>[
                ...store.habits.map(
                  (Habit habit) => Padding(
                    key: ValueKey<String>(habit.id),
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TodayHabitCard(habit: habit, store: store),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => showHabitEditor(context, store),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add a habit'),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _ChecklistHeader extends StatelessWidget {
  const _ChecklistHeader({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: <Widget>[
        Text(
          'Daily checklist',
          style: textTheme.titleLarge?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (!store.isEmpty)
          Text(
            '${store.completedToday} of ${store.totalHabits} done',
            style: textTheme.labelLarge?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({required this.store});

  final HabitStore store;

  String _supportingText() {
    final done = store.completedToday;
    final total = store.totalHabits;
    if (done == total) return 'All done for today.';
    if (done == 0) return 'One check is all it takes to start.';
    return '${total - done} to go. Keep your own pace.';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final onContainer = scheme.onPrimaryContainer;
    final done = store.completedToday;
    final total = store.totalHabits;
    final progress = store.todayProgress;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'TODAY',
                      style: textTheme.labelSmall?.copyWith(
                        color: onContainer.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      total == 0 ? 'No habits yet' : '$done of $total complete',
                      style: textTheme.titleLarge?.copyWith(
                        color: onContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      total == 0 ? 'Add a habit to start your checklist.' : _supportingText(),
                      style: textTheme.bodyMedium?.copyWith(
                        color: onContainer.withValues(alpha: 0.82),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _ProgressRing(progress: progress),
            ],
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: progress),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, double value, Widget? child) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  color: scheme.primary,
                  backgroundColor: onContainer.withValues(alpha: 0.14),
                  semanticsLabel: 'Daily progress',
                  semanticsValue: '${(value * 100).round()}%',
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final target = progress.clamp(0.0, 1.0).toDouble();

    return ExcludeSemantics(
      child: SizedBox(
        width: 84,
        height: 84,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: target),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double value, Widget? child) {
            return CustomPaint(
              painter: _ProgressRingPainter(
                progress: value,
                trackColor: scheme.onPrimaryContainer.withValues(alpha: 0.16),
                fillColor: scheme.primary,
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(17),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${(value * 100).round()}%',
                      style: textTheme.titleMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({
    required this.progress,
    required this.trackColor,
    required this.fillColor,
  });

  final double progress;
  final Color trackColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    const double stroke = 9;
    final Rect rect = Offset(stroke / 2, stroke / 2) &
        Size(size.width - stroke, size.height - stroke);
    final Paint trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = trackColor;
    final Paint fillPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = fillColor;

    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);
    if (progress > 0) {
      canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.fillColor != fillColor;
  }
}

class TodayHabitCard extends StatelessWidget {
  const TodayHabitCard({
    super.key,
    required this.habit,
    required this.store,
  });

  final Habit habit;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final palette = context.habitPalette;
    final done = habit.isCompletedOn(store.today);
    final streak = store.currentStreak(habit);
    final titleColor = done ? palette.onSuccessContainer : scheme.onSurface;
    final subtitleColor =
        done ? palette.onSuccessContainer.withValues(alpha: 0.8) : scheme.onSurfaceVariant;
    final subtitle = done
        ? 'Done today'
        : (streak > 0 ? '$streak day${streak == 1 ? '' : 's'} streak' : 'Every day');

    return Semantics(
      container: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: done ? palette.successContainer : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: done
                ? palette.success.withValues(alpha: 0.45)
                : scheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: <Widget>[
              const SizedBox(width: 6),
              HabitCheckButton(
                habit: habit,
                done: done,
                onPressed: () => store.toggleCompletion(habit.id),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => showHabitEditor(context, store, habit: habit),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 12, 12, 12),
                    child: Row(
                      children: <Widget>[
                        HabitEmojiTile(habit: habit, size: 44),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                habit.name,
                                style: textTheme.titleMedium?.copyWith(
                                  color: titleColor,
                                  fontWeight: FontWeight.w600,
                                  decoration: done
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                  decorationColor: titleColor.withValues(alpha: 0.6),
                                  decorationThickness: 1.6,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                style: textTheme.bodySmall?.copyWith(
                                  color: subtitleColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
