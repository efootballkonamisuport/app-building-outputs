import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker_controller.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.controller,
    required this.onAddHabit,
  });

  final HabitTrackerController controller;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final today = controller.today;
        final habits = controller.habitsForDay(today);
        final done = controller.completedCount(today);
        final total = habits.length;
        final allDone = total > 0 && done == total;

        return CustomScrollView(
          primary: false,
          slivers: [
            const SliverAppBar.large(title: Text('Today')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    formatFullDate(today),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _greeting(done: done, total: total),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (habits.isEmpty)
                    ScreenEmptyState(
                      icon: Icons.event_available_rounded,
                      title: controller.hasHabits
                          ? 'A lighter day'
                          : 'Your checklist is ready',
                      message: controller.hasHabits
                          ? 'No habits are scheduled for today. Enjoy the pause, or add something new to your routine.'
                          : 'Add your first habit and start with one small win today.',
                      actionLabel:
                          controller.hasHabits ? 'New habit' : 'Create a habit',
                      onAction: onAddHabit,
                    )
                  else ...[
                    _DailySummaryCard(
                        done: done, total: total, allDone: allDone),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Daily checklist',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        CountPill(
                          label: '$done of $total',
                          icon: Icons.checklist_rounded,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _TodayHabitCard(
                          habit: habit,
                          completed: habit.isCompletedOn(today),
                          streak: habit.currentStreak(today),
                          onToggle: () => _toggleHabit(
                            habit,
                            done: done,
                            total: total,
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onAddHabit,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('New habit'),
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }

  void _toggleHabit(
    Habit habit, {
    required int done,
    required int total,
  }) {
    final willComplete =
        !habit.isCompletedOn(controller.today) && done + 1 == total;
    controller.toggleCompletion(habit.id, controller.today);
    if (willComplete) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  String _greeting({required int done, required int total}) {
    if (total == 0) return 'A lighter day. Nothing is scheduled.';
    if (done == total) return 'All done. You cleared today\'s load.';
    if (done > 0) return 'Nice start. Keep the rhythm going.';
    return 'A fresh checklist. Pick one small win to begin.';
  }
}

class _DailySummaryCard extends StatelessWidget {
  const _DailySummaryCard({
    required this.done,
    required this.total,
    required this.allDone,
  });

  final int done;
  final int total;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final remaining = total - done;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          _ProgressRing(done: done, total: total),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (allDone) ...[
                  CountPill(
                    icon: Icons.auto_awesome_rounded,
                    label: 'All clear',
                    backgroundColor: scheme.secondaryContainer,
                    foregroundColor: scheme.onSecondaryContainer,
                  ),
                  const SizedBox(height: 10),
                ],
                Text(
                  allDone
                      ? 'Today is complete'
                      : '$remaining ${remaining == 1 ? 'habit' : 'habits'} to go',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  allDone
                      ? 'Every habit on your checklist is done. Enjoy the win.'
                      : '$done of $total checked off. Keep going at your own pace.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final value = total == 0 ? 0.0 : done / total;

    return Semantics(
      label: '$done of $total habits complete',
      child: ExcludeSemantics(
        child: SizedBox(
          width: 96,
          height: 96,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: value),
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedValue, _) {
                    return CircularProgressIndicator(
                      value: animatedValue,
                      strokeWidth: 9,
                      strokeCap: StrokeCap.round,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: scheme.primary,
                    );
                  },
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$done/$total',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'done',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayHabitCard extends StatelessWidget {
  const _TodayHabitCard({
    required this.habit,
    required this.completed,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final background = completed
        ? Color.alphaBlend(
            scheme.primaryContainer.withValues(alpha: isDark ? 0.32 : 0.55),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;
    final borderColor = completed
        ? scheme.primary.withValues(alpha: 0.35)
        : scheme.outlineVariant.withValues(alpha: 0.6);

    final streakLabel = streak > 0 ? '$streak-day streak' : 'Start a streak';
    final subtitle = completed
        ? 'Done today, $streakLabel'
        : '${habit.scheduleLabel}, $streakLabel';

    return Semantics(
      container: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            excludeFromSemantics: true,
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
              child: Row(
                children: [
                  HabitBadge(
                    emoji: habit.emoji,
                    accentIndex: habit.accentIndex,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 220),
                          style: theme.textTheme.titleMedium!.copyWith(
                            fontWeight: FontWeight.w700,
                            color: completed
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                            decoration: completed
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            decorationColor: scheme.onSurfaceVariant,
                          ),
                          child: Text(
                            habit.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Checkbox(
                    value: completed,
                    onChanged: (_) => onToggle(),
                    semanticLabel: '${habit.title}, $subtitle',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
