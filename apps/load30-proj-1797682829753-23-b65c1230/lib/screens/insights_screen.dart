import 'package:flutter/material.dart';

import '../habit_scope.dart';
import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/app_empty_state.dart';
import '../widgets/habit_visuals.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.onAddHabit});

  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.activeHabits;
    final DateTime today = dateOnly(DateTime.now());
    final List<DateTime> days = lastDays(7, end: today);
    final int todayDone = store.completedOn(today);

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('Insights')),
          if (store.isLoading)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverToBoxAdapter(child: _InsightsSkeleton()),
            )
          else if (habits.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: AppEmptyState(
                  icon: Icons.insights_outlined,
                  title: 'No insights yet',
                  message:
                      'Add a habit and check in for a few days. Your progress and streaks will show up here.',
                  actionLabel: 'Add habit',
                  onAction: onAddHabit,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.list(
                children: <Widget>[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 20,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: _Stat(
                              value: '${store.totalCheckIns}',
                              label: 'Total check-ins',
                            ),
                          ),
                          Expanded(
                            child: _Stat(
                              value: '${store.bestActiveStreak}',
                              label: 'Best streak',
                            ),
                          ),
                          Expanded(
                            child: _Stat(
                              value: '$todayDone/${habits.length}',
                              label: 'Done today',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Last 7 days',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          SizedBox(
                            height: 180,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: <Widget>[
                                for (final DateTime day in days)
                                  Expanded(
                                    child: _DayBar(
                                      day: day,
                                      count: store.completedOn(day),
                                      total: habits.length,
                                      isToday: dateKey(day) == dateKey(today),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Check-ins per day out of ${habits.length} active habits.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Streaks',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: <Widget>[
                        for (int i = 0; i < habits.length; i++) ...<Widget>[
                          if (i > 0)
                            const Divider(height: 1, indent: 16, endIndent: 16),
                          _StreakRow(store: store, habit: habits[i]),
                        ],
                      ],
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

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Column(
      children: <Widget>[
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.count,
    required this.total,
    required this.isToday,
  });

  final DateTime day;
  final int count;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double ratio = total == 0 ? 0 : count / total;

    return Semantics(
      label: '${weekdayLong(day)}: $count of $total habits done',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$count',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double available = constraints.maxHeight;
                  final double raw = available * ratio;
                  double height;
                  if (count == 0) {
                    height = available < 8 ? available : 8;
                  } else if (raw < 12) {
                    height = available < 12 ? available : 12;
                  } else {
                    height = raw;
                  }
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: 24,
                      height: height,
                      decoration: BoxDecoration(
                        color: count == 0
                            ? scheme.surfaceContainerHighest
                            : isToday
                                ? scheme.primary
                                : scheme.primary.withValues(alpha: 0.42),
                        borderRadius: BorderRadius.circular(8),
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
                weekdayShort(day),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakRow extends StatelessWidget {
  const _StreakRow({required this.store, required this.habit});

  final HabitStore store;
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int current = store.currentStreak(habit.id);
    final int best = store.longestStreak(habit.id);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: habitContainer(context, habit.color),
              shape: BoxShape.circle,
            ),
            child: Icon(
              habit.icon,
              size: 22,
              color: habitForeground(context, habit.color),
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
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Current: $current ${current == 1 ? 'day' : 'days'}, best: $best ${best == 1 ? 'day' : 'days'}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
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

class _InsightsSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final Color placeholder = Theme.of(context).colorScheme.surfaceContainerHigh;

    Widget block({required double height, double radius = 20}) {
      return Container(
        height: height,
        decoration: BoxDecoration(
          color: placeholder,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
    }

    return Semantics(
      label: 'Loading insights',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          block(height: 104),
          const SizedBox(height: 24),
          block(height: 20, radius: 10),
          const SizedBox(height: 8),
          block(height: 248),
          const SizedBox(height: 24),
          block(height: 20, radius: 10),
          const SizedBox(height: 8),
          block(height: 220),
        ],
      ),
    );
  }
}
