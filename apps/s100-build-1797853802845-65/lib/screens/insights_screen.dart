import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_form_sheet.dart';
import '../widgets/skeleton.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Insights')),
          body: store.isLoading
              ? const InsightsSkeleton()
              : _InsightsBody(store: store),
        );
      },
    );
  }
}

class _InsightsBody extends StatelessWidget {
  const _InsightsBody({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;

    if (habits.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: <Widget>[
          EmptyState(
            icon: Icons.insights_rounded,
            title: 'Nothing to measure yet',
            message: 'Add a habit and check it off to see progress here.',
            actionLabel: 'Add a habit',
            onAction: () => showHabitFormSheet(context, store),
          ),
        ],
      );
    }

    final ranked = List<Habit>.of(habits)
      ..sort((a, b) => b.currentStreak().compareTo(a.currentStreak()));
    final bestStreak = store.bestStreak;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: <Widget>[
        Text(
          'Overview',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _StatCard(
                icon: Icons.today_rounded,
                value: '${(store.todayProgress * 100).round()}%',
                label: 'Done today',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.local_fire_department_rounded,
                value: '$bestStreak',
                label: 'Best day streak',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _StatCard(
                icon: Icons.date_range_rounded,
                value: '${(store.weeklyProgress * 100).round()}%',
                label: 'Last 7 days',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.task_alt_rounded,
                value: '${store.totalCompletions}',
                label: 'Total check-ins',
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Weekly activity',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        _WeekCard(store: store),
        const SizedBox(height: 24),
        Text(
          'Streaks',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Keep a run going by checking off each day.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        for (final habit in ranked) ...<Widget>[
          _StreakTile(habit: habit),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: scheme.tertiary, size: 22),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final localization = MaterialLocalizations.of(context);
    final today = DateTime.now();
    final total = store.totalHabits;

    final days = <DateTime>[
      for (var i = 6; i >= 0; i--)
        DateTime(
          today.year,
          today.month,
          today.day,
        ).subtract(Duration(days: i)),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: SizedBox(
        height: 148,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final day in days)
              Expanded(
                child: _DayBar(
                  label: localization.narrowWeekdays[day.weekday % 7],
                  value: total == 0
                      ? 0
                      : store.habits
                                .where((habit) => habit.isDoneOn(day))
                                .length /
                            total,
                  isToday:
                      day.year == today.year &&
                      day.month == today.month &&
                      day.day == today.day,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.label,
    required this.value,
    required this.isToday,
  });

  final String label;
  final double value;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final clamped = value.clamp(0.0, 1.0);
    final percent = (clamped * 100).round();

    return Semantics(
      label: '$percent percent complete',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Column(
          children: <Widget>[
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final height = constraints.maxHeight * clamped;
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: 22,
                      height: height < 6 ? 6 : height,
                      decoration: BoxDecoration(
                        color: isToday
                            ? scheme.primary
                            : scheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakTile extends StatelessWidget {
  const _StreakTile({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streak = habit.currentStreak();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: <Widget>[
          Text(habit.emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              habit.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            Icons.local_fire_department_rounded,
            size: 18,
            color: streak > 0 ? scheme.tertiary : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            streak == 0
                ? 'None yet'
                : '$streak ${streak == 1 ? 'day' : 'days'}',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
