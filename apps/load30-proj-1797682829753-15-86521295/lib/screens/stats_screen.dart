import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  static const List<String> _dayLetters = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          if (store.habits.isEmpty) {
            return EmptyState(
              icon: Icons.insights_outlined,
              title: 'Nothing to track yet',
              message:
                  'Add a habit to see your streaks and weekly progress here.',
              actionLabel: 'Add your first habit',
              onAction: onAddHabit,
            );
          }

          final today = store.today;
          final weekCompletions = store.habits.fold<int>(
            0,
            (sum, habit) => sum + habit.completionsInLastDays(7, today),
          );
          final possible = store.habits.length * 7;
          final weekRate = possible == 0 ? 0.0 : weekCompletions / possible;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: <Widget>[
              Text(
                'Your momentum',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _Stat(
                          label: 'Today',
                          value: '${store.completedToday}/${store.totalToday}',
                        ),
                        const VerticalDivider(width: 1),
                        _Stat(
                          label: 'Best streak',
                          value: '${store.bestStreak}d',
                        ),
                        const VerticalDivider(width: 1),
                        _Stat(
                          label: 'This week',
                          value: '${(weekRate * 100).round()}%',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Last 7 days', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 20, 12, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List<Widget>.generate(7, (index) {
                      final date = DateTime(
                        today.year,
                        today.month,
                        today.day - (6 - index),
                      );
                      final completed = store.completedOn(date);
                      final ratio = store.habits.isEmpty
                          ? 0.0
                          : completed / store.habits.length;
                      final isToday = index == 6;
                      return Expanded(
                        child: _DayBar(
                          letter: _dayLetters[date.weekday - 1],
                          day: date.day,
                          ratio: ratio,
                          isToday: isToday,
                        ),
                      );
                    }),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Habit breakdown', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              ...store.habits.map(
                (habit) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _HabitBreakdown(habit: habit, store: store),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: onAddHabit,
                icon: const Icon(Icons.add),
                label: const Text('Add habit'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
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
    required this.letter,
    required this.day,
    required this.ratio,
    required this.isToday,
  });

  final String letter;
  final int day;
  final double ratio;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          height: 120,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: <Widget>[
              Container(
                width: 22,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              FractionallySizedBox(
                heightFactor: ratio.clamp(0.0, 1.0),
                child: Container(
                  width: 22,
                  decoration: BoxDecoration(
                    color: isToday
                        ? scheme.primary
                        : scheme.primary.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          letter,
          style: theme.textTheme.labelMedium?.copyWith(
            color: isToday ? scheme.primary : scheme.onSurfaceVariant,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          '$day',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _HabitBreakdown extends StatelessWidget {
  const _HabitBreakdown({required this.habit, required this.store});

  final Habit habit;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accent = isDark
        ? Color.lerp(habit.color, Colors.white, 0.45)!
        : habit.color;
    final done = habit.completionsInLastDays(7, store.today);
    final rate = done / 7;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(habit.icon, size: 20, color: accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    habit.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${(rate * 100).round()}%',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: rate,
                minHeight: 8,
                color: accent,
                backgroundColor: scheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              done == 1 ? '1 of 7 days' : '$done of 7 days',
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
