import 'package:flutter/material.dart';

import '../habit_editor_sheet.dart';
import '../habit_tracker_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key, required this.state});

  final HabitTrackerState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final habits = state.habits;

    return LayoutBuilder(
      builder: (context, constraints) {
        final inset = horizontalInset(constraints.maxWidth);
        return CustomScrollView(
          key: const PageStorageKey<String>('progress-scroll'),
          slivers: [
            const SliverAppBar.large(
              pinned: true,
              title: Text('Progress'),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(inset, 0, inset, 32),
              sliver: SliverList.list(
                children: [
                  if (habits.isEmpty)
                    EmptyStateCard(
                      icon: Icons.insights_rounded,
                      title: 'Your progress will bloom here',
                      message:
                          'Once you add a habit and start checking it off, you will see your weekly rhythm and streaks.',
                      actionLabel: 'Create your first habit',
                      onAction: () => showHabitEditor(context, state),
                    )
                  else ...[
                    _WeeklyOverviewCard(
                      days: state.lastSevenDays,
                      completed: state.weeklyCompleted,
                      scheduled: state.weeklyScheduled,
                      rate: state.weeklyRate,
                      today: state.today,
                    ),
                    const SizedBox(height: 16),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _StatCard(
                              icon: Icons.local_fire_department_rounded,
                              label: 'Best current streak',
                              value: pluralize(
                                state.bestCurrentStreak,
                                'day',
                              ),
                              caption: state.bestCurrentStreak == 0
                                  ? 'Check in today to begin.'
                                  : 'Your longest active run.',
                              background: scheme.tertiaryContainer,
                              foreground: scheme.onTertiaryContainer,
                              iconBackground: scheme.surface.withValues(
                                alpha: 0.55,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.task_alt_rounded,
                              label: 'Total check-ins',
                              value: '${state.totalCheckIns}',
                              caption: 'Small steps that added up.',
                              background: semantic.successContainer,
                              foreground: semantic.onSuccessContainer,
                              iconBackground: scheme.surface.withValues(
                                alpha: 0.55,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SectionHeader(
                      title: 'Habit by habit',
                      trailing: StatusPill(
                        icon: Icons.date_range_rounded,
                        label: 'Last 7 days',
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (var index = 0; index < habits.length; index++) ...[
                      _HabitProgressCard(
                        habit: habits[index],
                        streak: state.currentStreak(habits[index]),
                        done: state.weeklyDone(habits[index]),
                        target: state.weeklyTarget(habits[index]),
                      ),
                      if (index < habits.length - 1) const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => showHabitEditor(context, state),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add another habit'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.info_outline_rounded,
                            size: 16,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Check-ins stay here until the app closes.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _WeeklyOverviewCard extends StatelessWidget {
  const _WeeklyOverviewCard({
    required this.days,
    required this.completed,
    required this.scheduled,
    required this.rate,
    required this.today,
  });

  final List<DaySummary> days;
  final int completed;
  final int scheduled;
  final double rate;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (rate * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  'This week',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$percent%',
                style: theme.textTheme.displaySmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$completed of $scheduled check-ins',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: rate.clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 10,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: scheme.primary,
                  semanticsLabel: 'Weekly completion',
                  semanticsValue: '$percent%',
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          Text('Last 7 days', style: theme.textTheme.titleSmall),
          const SizedBox(height: 12),
          SizedBox(
            height: 156,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final day in days)
                  Expanded(
                    child: _DayBar(
                      summary: day,
                      isToday: DateUtils.isSameDay(day.date, today),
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

class _DayBar extends StatelessWidget {
  const _DayBar({required this.summary, required this.isToday});

  final DaySummary summary;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ratio = summary.rate.clamp(0.0, 1.0);
    final hasProgress = summary.completed > 0;
    final semanticLabel =
        '${weekdayName(summary.date)}: ${summary.completed} of ${summary.scheduled} habits done';

    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Column(
            children: [
              Expanded(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                    begin: 0,
                    end: hasProgress ? ratio.clamp(0.10, 1.0) : 0.0,
                  ),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final maxHeight = constraints.maxHeight;
                        final height = hasProgress
                            ? (maxHeight * value).clamp(8.0, maxHeight)
                            : 4.0;
                        return Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: 24,
                            height: height,
                            decoration: BoxDecoration(
                              color: hasProgress
                                  ? (isToday
                                        ? scheme.primary
                                        : scheme.primary.withValues(alpha: 0.55))
                                  : scheme.outlineVariant,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  weekdayShort(summary.date),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isToday
                        ? scheme.onSurface
                        : scheme.onSurfaceVariant,
                    fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.caption,
    required this.background,
    required this.foreground,
    required this.iconBackground,
  });

  final IconData icon;
  final String label;
  final String value;
  final String caption;
  final Color background;
  final Color foreground;
  final Color iconBackground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 22, color: foreground),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            caption,
            style: theme.textTheme.bodySmall?.copyWith(
              color: foreground,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitProgressCard extends StatelessWidget {
  const _HabitProgressCard({
    required this.habit,
    required this.streak,
    required this.done,
    required this.target,
  });

  final Habit habit;
  final int streak;
  final int done;
  final int target;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ratio = target == 0 ? 0.0 : done / target;
    final streakLabel = streak > 0 ? pluralize(streak, 'day') : 'No streak';
    final progressLabel = '$done of $target this week';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HabitGlyph(habit: habit, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      progressLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 128),
                child: StatusPill(
                  label: streakLabel,
                  icon: Icons.local_fire_department_rounded,
                  backgroundColor: streak > 0
                      ? scheme.tertiaryContainer
                      : scheme.surfaceContainerHighest,
                  foregroundColor: streak > 0
                      ? scheme.onTertiaryContainer
                      : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: ratio.clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: habit.accent.colorFor(theme.brightness),
                  semanticsLabel: '${habit.name} weekly progress',
                  semanticsValue: '$done of $target',
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
