import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/date_labels.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/skeleton.dart';

/// Weekly rhythm and streak overview.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final days = List<DateTime>.generate(
      7,
      (index) => store.today.subtract(Duration(days: 6 - index)),
    );

    final weekDone = days.fold<int>(
      0,
      (sum, day) => sum + store.completionsOn(day),
    );
    final weekPossible = habits.length * 7;
    final weekPercent =
        weekPossible == 0 ? 0 : ((weekDone / weekPossible) * 100).round();

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('Progress')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: <Widget>[
                if (store.isLoading)
                  const _ProgressSkeleton()
                else if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.insights_rounded,
                    title: 'Progress starts with one habit',
                    message:
                        'Add a habit and your weekly rhythm and streaks will '
                        'show up here.',
                    actionLabel: 'Add a habit',
                    onAction: () => showAddHabitSheet(context, store),
                  )
                else ...<Widget>[
                  Text(
                    'Your week',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'A gentle look at how your daily checklist is going.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SummaryCard(
                    weekPercent: weekPercent,
                    bestStreak: store.bestStreak,
                    totalCheckIns: store.totalCompletions,
                  ),
                  const SizedBox(height: 16),
                  _WeekChartCard(days: days, store: store),
                  const SizedBox(height: 24),
                  Text(
                    'Habit streaks',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < habits.length; i++) ...<Widget>[
                    _HabitStreakCard(
                      habit: habits[i],
                      today: store.today,
                    ),
                    if (i != habits.length - 1) const SizedBox(height: 12),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.weekPercent,
    required this.bestStreak,
    required this.totalCheckIns,
  });

  final int weekPercent;
  final int bestStreak;
  final int totalCheckIns;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _Stat(value: '$weekPercent%', label: 'This week'),
              ),
              VerticalDivider(color: scheme.outlineVariant),
              Expanded(
                child: _Stat(value: '$bestStreak', label: 'Day streak'),
              ),
              VerticalDivider(color: scheme.outlineVariant),
              Expanded(
                child: _Stat(
                  value: '$totalCheckIns',
                  label: 'Check-ins',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _WeekChartCard extends StatelessWidget {
  const _WeekChartCard({required this.days, required this.store});

  final List<DateTime> days;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final summary = days
        .map(
          (day) => '${weekdayShort(day)} ${store.completionsOn(day)} of '
              '${store.habits.length}',
        )
        .join(', ');

    return Semantics(
      label: 'Last seven days: $summary',
      child: ExcludeSemantics(
        child: Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.7),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Last 7 days',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'How many habits you checked off each day.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 140,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      for (final day in days)
                        Expanded(
                          child: _DayBar(
                            day: day,
                            fraction: store.fractionOn(day),
                            isToday: DateUtils.isSameDay(day, store.today),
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
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.fraction,
    required this.isToday,
  });

  final DateTime day;
  final double fraction;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final complete = fraction >= 1;

    final Color barColor;
    if (complete) {
      barColor = scheme.success;
    } else if (isToday) {
      barColor = scheme.primary;
    } else {
      barColor = scheme.primary.withValues(alpha: 0.5);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          Container(
            height: 100,
            width: double.infinity,
            alignment: Alignment.bottomCenter,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: FractionallySizedBox(
              heightFactor: fraction == 0 ? 0.08 : fraction,
              widthFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: fraction == 0 ? scheme.outlineVariant : barColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            weekdayShort(day),
            maxLines: 1,
            overflow: TextOverflow.fade,
            softWrap: false,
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

class _HabitStreakCard extends StatelessWidget {
  const _HabitStreakCard({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streak = habit.currentStreak(today);
    final weekDone = habit.completionsInLast(today, 7);
    final days = List<DateTime>.generate(
      7,
      (index) => today.subtract(Duration(days: 6 - index)),
    );

    return Semantics(
      container: true,
      label: '${habit.name}, $streak day streak, $weekDone of 7 days this week',
      child: ExcludeSemantics(
        child: Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.7),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    habit.icon,
                    size: 22,
                    color: scheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        streak == 0
                            ? 'No active streak yet'
                            : '$streak day streak',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: streak > 0
                              ? scheme.success
                              : scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          for (var i = 0; i < days.length; i++) ...<Widget>[
                            _DayDot(done: habit.isDoneOn(days[i])),
                            if (i != days.length - 1) const SizedBox(width: 6),
                          ],
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              '$weekDone of 7',
                              maxLines: 1,
                              overflow: TextOverflow.fade,
                              softWrap: false,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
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
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? scheme.success : scheme.surfaceContainerHighest,
        border: Border.all(
          color: done
              ? scheme.success
              : scheme.outlineVariant.withValues(alpha: 0.9),
        ),
      ),
    );
  }
}

class _ProgressSkeleton extends StatelessWidget {
  const _ProgressSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SkeletonBox(width: 160, height: 28),
        const SizedBox(height: 8),
        const SkeletonBox(width: 260, height: 14),
        const SizedBox(height: 16),
        const SkeletonBox(height: 112, radius: 20),
        const SizedBox(height: 16),
        const SkeletonBox(height: 220, radius: 20),
        const SizedBox(height: 24),
        const SkeletonBox(width: 150, height: 22),
        const SizedBox(height: 12),
        for (var i = 0; i < 3; i++) ...<Widget>[
          const SkeletonBox(height: 96, radius: 18),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
