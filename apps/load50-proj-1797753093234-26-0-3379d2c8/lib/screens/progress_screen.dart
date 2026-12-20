import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../widgets/bottom_cta.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.tracker,
    required this.onOpenHabits,
  });

  final HabitTracker tracker;
  final VoidCallback onOpenHabits;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = tracker.habits;

    if (habits.isEmpty) {
      return CustomScrollView(
        primary: false,
        slivers: <Widget>[
          SliverAppBar.large(
            pinned: true,
            title: const Text('Progress'),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: EmptyState(
                icon: Icons.insights_rounded,
                title: 'Progress starts with a habit',
                message:
                    'Create a habit and check it off for a few days. Your weekly rhythm will appear here.',
                actionLabel: 'Create a habit',
                onAction: () => showHabitEditor(context, tracker),
              ),
            ),
          ),
        ],
      );
    }

    final today = tracker.today;
    final week = tracker.recentDays(7);
    final weekStart = week.first.date;
    final weekEnd = week.last.date;
    final totals = tracker.totalsFor(weekStart, weekEnd);
    final rate = totals.rate;
    final percent = (rate * 100).round();
    final noSchedule = totals.scheduled == 0;

    final String heroMessage;
    if (noSchedule) {
      heroMessage =
          'Nothing is scheduled yet. Add a habit for today and it will show up here.';
    } else if (rate >= 1) {
      heroMessage = 'A perfect week. Every check-in done.';
    } else if (rate >= 0.7) {
      heroMessage = 'Strong week. Your routine is sticking.';
    } else if (rate >= 0.4) {
      heroMessage = 'Steady progress. A few more check-ins to go.';
    } else if (rate > 0) {
      heroMessage = 'Every check-in counts. Keep building.';
    } else {
      heroMessage = 'No check-ins yet this week. Start with one today.';
    }

    final bestStreak = tracker.bestCurrentStreak;

    return Column(
      children: <Widget>[
        Expanded(
          child: CustomScrollView(
            primary: false,
            slivers: <Widget>[
              SliverAppBar.large(
                pinned: true,
                title: const Text('Progress'),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    _WeeklyHero(
                      completed: totals.completed,
                      scheduled: totals.scheduled,
                      percent: percent,
                      rate: rate,
                      noSchedule: noSchedule,
                      message: heroMessage,
                    ),
                    const SizedBox(height: 16),
                    _WeeklyChart(summaries: week, today: today),
                    const SizedBox(height: 16),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Expanded(
                            child: _StatCard(
                              icon: Icons.local_fire_department_rounded,
                              iconColor: scheme.tertiary,
                              label: 'Best active streak',
                              value:
                                  '$bestStreak ${bestStreak == 1 ? 'day' : 'days'}',
                              caption: 'Across all habits',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.task_alt_rounded,
                              iconColor: scheme.primary,
                              label: 'Total check-ins',
                              value: '${tracker.totalCheckIns}',
                              caption: 'Logged this session',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 0, 6),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'By habit',
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: scheme.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: onOpenHabits,
                            icon: const Icon(Icons.tune_rounded, size: 18),
                            label: const Text('Manage'),
                          ),
                        ],
                      ),
                    ),
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _HabitProgressCard(
                          habit: habit,
                          tracker: tracker,
                          start: weekStart,
                          end: weekEnd,
                        ),
                      ),
                  ]),
                ),
              ),
            ],
          ),
        ),
        BottomCta(
          label: 'New habit',
          icon: Icons.add_rounded,
          onPressed: () => showHabitEditor(context, tracker),
        ),
      ],
    );
  }
}

class _WeeklyHero extends StatelessWidget {
  const _WeeklyHero({
    required this.completed,
    required this.scheduled,
    required this.percent,
    required this.rate,
    required this.noSchedule,
    required this.message,
  });

  final int completed;
  final int scheduled;
  final int percent;
  final double rate;
  final bool noSchedule;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final headline = noSchedule
        ? 'Nothing scheduled yet'
        : '$completed of $scheduled complete';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'LAST 7 DAYS',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  headline,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Semantics(
            label: '$percent percent complete over the last seven days',
            child: ExcludeSemantics(
              child: SizedBox(
                width: 90,
                height: 90,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox.expand(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: rate),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutCubic,
                        builder: (BuildContext context, double value,
                            Widget? child) {
                          return CircularProgressIndicator(
                            value: value,
                            strokeWidth: 9,
                            strokeCap: StrokeCap.round,
                            backgroundColor: scheme.onPrimaryContainer
                                .withValues(alpha: 0.16),
                            color: scheme.onPrimaryContainer,
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$percent%',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.summaries, required this.today});

  final List<DaySummary> summaries;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.bar_chart_rounded, size: 20, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Day by day',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Completed habits out of those scheduled',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 168,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (final summary in summaries)
                    Expanded(
                      child: _DayBar(
                        summary: summary,
                        isToday: summary.date == today,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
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
    final date = summary.date;
    final fillColor =
        isToday ? scheme.primary : scheme.primary.withValues(alpha: 0.55);
    final semanticLabel = summary.hasSchedule
        ? '${weekdayNames[date.weekday - 1]}, ${monthNames[date.month - 1]} ${date.day}: ${summary.completed} of ${summary.scheduled} completed'
        : '${weekdayNames[date.weekday - 1]}, ${monthNames[date.month - 1]} ${date.day}: nothing scheduled';

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: semanticLabel,
      child: Column(
        children: <Widget>[
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final fillHeight = summary.hasSchedule
                    ? constraints.maxHeight * summary.rate.clamp(0.0, 1.0)
                    : 0.0;
                return Center(
                  child: Container(
                    width: 20,
                    alignment: Alignment.bottomCenter,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: fillHeight),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      builder:
                          (BuildContext context, double height, Widget? child) {
                        return Container(
                          width: 20,
                          height: height,
                          decoration: BoxDecoration(
                            color: fillColor,
                            borderRadius: BorderRadius.circular(10),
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: isToday ? scheme.secondaryContainer : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              weekdayInitials[date.weekday]!,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isToday
                    ? scheme.onSecondaryContainer
                    : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${date.day}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: isToday ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.caption,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 22, color: iconColor),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              caption,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitProgressCard extends StatelessWidget {
  const _HabitProgressCard({
    required this.habit,
    required this.tracker,
    required this.start,
    required this.end,
  });

  final Habit habit;
  final HabitTracker tracker;
  final DateTime start;
  final DateTime end;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = HabitTint.of(context, habit.accent.seed);
    final summary = tracker.totalsForHabit(habit, start, end);
    final percent = (summary.rate * 100).round();
    final detail = summary.scheduled == 0
        ? 'No check-ins scheduled this week'
        : '${summary.completed} of ${summary.scheduled} check-ins this week';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                ExcludeSemantics(
                  child: Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tint.container,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      habit.emoji,
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(fontSize: 20, height: 1),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        detail,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  summary.scheduled == 0 ? 'Not yet' : '$percent%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: summary.rate,
                minHeight: 8,
                backgroundColor: scheme.surfaceContainerHighest,
                color: tint.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
