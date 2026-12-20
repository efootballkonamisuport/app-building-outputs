import 'package:flutter/material.dart';

import '../date_helpers.dart';
import '../habit_actions.dart';
import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime today = DateTime.now();
    final List<DateTime> days = store.lastSevenDays(from: today);
    final int totalCheckIns = days
        .map((DateTime day) => store.doneCount(day))
        .fold<int>(0, (int sum, int value) => sum + value);

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.large(title: const Text('Progress')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              Text(
                'Your last seven days at a glance.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              if (store.isEmpty)
                EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'Nothing to chart yet',
                  message:
                      'Add a habit and check it off to see your progress here.',
                  actionLabel: 'Add a habit',
                  onAction: () => addHabitFromSheet(context, store),
                )
              else ...<Widget>[
                _WeekCard(
                    days: days, store: store, totalCheckIns: totalCheckIns),
                const SizedBox(height: 24),
                Text('Streaks', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                for (final Habit habit in store.habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _StreakCard(habit: habit, days: days, store: store),
                  ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.days,
    required this.store,
    required this.totalCheckIns,
  });

  final List<DateTime> days;
  final HabitStore store;
  final int totalCheckIns;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String todayKey = dayKey(DateTime.now());

    return Card(
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text('This week', style: theme.textTheme.titleMedium),
                ),
                Text(
                  totalCheckIns == 1
                      ? '1 check-in'
                      : '$totalCheckIns check-ins',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Each bar shows the share of habits completed.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: days.map((DateTime day) {
                final double ratio = store.completion(day);
                final bool isToday = dayKey(day) == todayKey;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          '${(ratio * 100).round()}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                          height: 14 + ratio * 72,
                          decoration: BoxDecoration(
                            color: isToday
                                ? scheme.primary
                                : scheme.primary.withValues(alpha: 0.38),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          weekdayShort(day).substring(0, 1),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isToday
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant,
                            fontWeight:
                                isToday ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({
    required this.habit,
    required this.days,
    required this.store,
  });

  final Habit habit;
  final List<DateTime> days;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = Color(habit.colorValue);
    final int streak = store.currentStreak(habit);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 20,
                  backgroundColor: accent.withValues(alpha: 0.16),
                  child: Text(
                    habit.emoji,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        streak == 1 ? '1 day streak' : '$streak day streak',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.local_fire_department_rounded,
                  size: 20,
                  color: streak > 0 ? scheme.tertiary : scheme.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: days.map((DateTime day) {
                final bool done = habit.isDoneOn(day);
                return Expanded(
                  child: Container(
                    height: 10,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: done ? accent : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
