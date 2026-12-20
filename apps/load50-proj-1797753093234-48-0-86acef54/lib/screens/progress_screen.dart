import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_tracker_controller.dart';
import '../utils/date_utils.dart';
import '../widgets/common.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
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

        if (!controller.hasHabits) {
          return CustomScrollView(
            primary: false,
            slivers: [
              const SliverAppBar.large(title: Text('Progress')),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ScreenEmptyState(
                      icon: Icons.insights_rounded,
                      title: 'No progress yet',
                      message:
                          'Add a habit and check it off to see your weekly rhythm and streaks here.',
                      actionLabel: 'Create a habit',
                      onAction: onAddHabit,
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        final days = List<_DayProgress>.generate(7, (index) {
          final date = addDays(today, index - 6);
          return _DayProgress(
            date: date,
            completed: controller.completedCount(date),
            scheduled: controller.scheduledCount(date),
          );
        });

        final totalScheduled =
            days.fold<int>(0, (sum, day) => sum + day.scheduled);
        final totalCompleted =
            days.fold<int>(0, (sum, day) => sum + day.completed);
        final rate = totalScheduled == 0
            ? 0
            : (totalCompleted / totalScheduled * 100).round();
        final perfectDays = days
            .where((day) => day.scheduled > 0 && day.completed == day.scheduled)
            .length;

        final habits = controller.habits.toList()
          ..sort((a, b) {
            final streakOrder =
                b.currentStreak(today).compareTo(a.currentStreak(today));
            if (streakOrder != 0) return streakOrder;
            return a.title.compareTo(b.title);
          });

        return CustomScrollView(
          primary: false,
          slivers: [
            const SliverAppBar.large(title: Text('Progress')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    'Your last seven days, at a glance.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 20),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final tileWidth = (constraints.maxWidth - 12) / 2;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SizedBox(
                            width: tileWidth,
                            child: _StatCard(
                              icon: Icons.trending_up_rounded,
                              label: '7-day rate',
                              value: '$rate%',
                              unit: 'completed',
                            ),
                          ),
                          SizedBox(
                            width: tileWidth,
                            child: _StatCard(
                              icon: Icons.local_fire_department_rounded,
                              label: 'Best streak',
                              value: '${controller.bestEverStreak}',
                              unit: controller.bestEverStreak == 1
                                  ? 'day'
                                  : 'days',
                            ),
                          ),
                          SizedBox(
                            width: tileWidth,
                            child: _StatCard(
                              icon: Icons.verified_rounded,
                              label: 'Perfect days',
                              value: '$perfectDays',
                              unit: 'of 7',
                            ),
                          ),
                          SizedBox(
                            width: tileWidth,
                            child: _StatCard(
                              icon: Icons.task_alt_rounded,
                              label: 'All check-ins',
                              value: '${controller.totalCheckIns}',
                              unit: 'total',
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  _WeekChartCard(
                    days: days,
                    today: today,
                    totalCompleted: totalCompleted,
                    totalScheduled: totalScheduled,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Streaks by habit',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _StreakList(habits: habits, today: today),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DayProgress {
  const _DayProgress({
    required this.date,
    required this.completed,
    required this.scheduled,
  });

  final DateTime date;
  final int completed;
  final int scheduled;
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
  });

  final IconData icon;
  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 5,
            runSpacing: 2,
            children: [
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  unit,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekChartCard extends StatelessWidget {
  const _WeekChartCard({
    required this.days,
    required this.today,
    required this.totalCompleted,
    required this.totalScheduled,
  });

  final List<_DayProgress> days;
  final DateTime today;
  final int totalCompleted;
  final int totalScheduled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'This week',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CountPill(
                icon: Icons.bar_chart_rounded,
                label: '$totalCompleted/$totalScheduled',
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Completed habits out of those scheduled each day.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 176,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final day in days)
                  Expanded(child: _DayBar(progress: day, today: today)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.progress, required this.today});

  final _DayProgress progress;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isToday = isSameDay(progress.date, today);
    final ratio =
        progress.scheduled == 0 ? 0.0 : progress.completed / progress.scheduled;
    final dayName = weekdayNames[progress.date.weekday - 1];
    final semanticsLabel = progress.scheduled == 0
        ? '$dayName: no habits scheduled'
        : '$dayName: ${progress.completed} of ${progress.scheduled} habits complete';

    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxBarHeight = constraints.maxHeight - 4;
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: 22,
                    height: maxBarHeight,
                    alignment: Alignment.bottomCenter,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: 0,
                        end: maxBarHeight * ratio,
                      ),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      builder: (context, fillHeight, _) {
                        return Container(
                          width: 22,
                          height: fillHeight,
                          decoration: BoxDecoration(
                            color: isToday
                                ? scheme.primary
                                : scheme.primary.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(11),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              progress.scheduled == 0
                  ? 'Rest'
                  : '${progress.completed}/${progress.scheduled}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: isToday
                ? BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  )
                : null,
            child: Text(
              weekdayInitial(progress.date.weekday),
              style: theme.textTheme.labelMedium?.copyWith(
                color: isToday ? scheme.onPrimary : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakList extends StatelessWidget {
  const _StreakList({required this.habits, required this.today});

  final List<Habit> habits;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var index = 0; index < habits.length; index++) ...[
            if (index > 0) const Divider(indent: 64, endIndent: 16),
            _StreakRow(habit: habits[index], today: today),
          ],
        ],
      ),
    );
  }
}

class _StreakRow extends StatelessWidget {
  const _StreakRow({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final current = habit.currentStreak(today);
    final best = habit.bestStreak(today);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(
        children: [
          HabitBadge(
            emoji: habit.emoji,
            accentIndex: habit.accentIndex,
            size: 40,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  habit.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Best streak: $best ${best == 1 ? 'day' : 'days'}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            label: current == 0
                ? 'No active streak'
                : '$current-day current streak',
            child: ExcludeSemantics(
              child: CountPill(
                icon: Icons.local_fire_department_rounded,
                label: '$current',
                backgroundColor: current > 0
                    ? scheme.secondaryContainer
                    : scheme.surfaceContainerHigh,
                foregroundColor: current > 0
                    ? scheme.onSecondaryContainer
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
