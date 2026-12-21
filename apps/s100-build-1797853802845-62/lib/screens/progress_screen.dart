import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/habit_editor.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.onOpenToday});

  final VoidCallback onOpenToday;

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final DateTime today = dayOnly(DateTime.now());
    final List<DateTime> days = <DateTime>[
      for (int i = 6; i >= 0; i--) addDays(today, -i),
    ];
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;

    if (store.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          Text(
            'Last 7 days',
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            '${formatShortDate(days.first)} to ${formatShortDate(days.last)}',
            style: text.labelLarge?.copyWith(color: scheme.primary),
          ),
          const SizedBox(height: 20),
          _EmptyProgress(
            onAdd: () {
              HapticFeedback.selectionClick();
              openHabitEditor(context);
            },
          ),
        ],
      );
    }

    final int total = store.habits.length;
    final int bestStreak = store.bestStreakOverall;
    final int weeklyCheckIns = store.weeklyCheckIns;
    final int perfectDays = store.perfectDaysThisWeek;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: <Widget>[
        Text(
          'Last 7 days',
          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          '${formatShortDate(days.first)} to ${formatShortDate(days.last)}',
          style: text.labelLarge?.copyWith(color: scheme.primary),
        ),
        const SizedBox(height: 8),
        Text(
          'A calm look at how your routine is going.',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Weekly check-ins',
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$weeklyCheckIns total',
                      style: text.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (int i = 0; i < days.length; i++)
                  _DayProgressRow(
                    date: days[i],
                    done: store.completionsOn(days[i]),
                    total: total,
                    isToday: i == days.length - 1,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Highlights',
          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double cardWidth = (constraints.maxWidth - 12) / 2;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                SizedBox(
                  width: cardWidth,
                  child: _StatCard(
                    icon: Icons.today_outlined,
                    label: 'Today',
                    value: '${store.completionsOn(today)}/$total',
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _StatCard(
                    icon: Icons.local_fire_department_outlined,
                    label: 'Best streak',
                    value: bestStreak == 1 ? '1 day' : '$bestStreak days',
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _StatCard(
                    icon: Icons.event_available_outlined,
                    label: 'This week',
                    value: '$weeklyCheckIns',
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _StatCard(
                    icon: Icons.auto_awesome_outlined,
                    label: 'Perfect days',
                    value: '$perfectDays',
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        Text(
          'Habit streaks',
          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        for (final Habit habit in store.habits)
          _HabitProgressCard(
            habit: habit,
            weeklyDone: store.weeklyDone(habit),
            streak: store.currentStreak(habit),
          ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () {
            HapticFeedback.selectionClick();
            onOpenToday();
          },
          icon: const Icon(Icons.checklist_rounded),
          label: const Text('Open today\'s checklist'),
        ),
      ],
    );
  }
}

class _DayProgressRow extends StatelessWidget {
  const _DayProgressRow({
    required this.date,
    required this.done,
    required this.total,
    required this.isToday,
  });

  final DateTime date;
  final int done;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final double rate = total == 0 ? 0 : done / total;

    return Semantics(
      label:
          '${weekdayLong[date.weekday - 1]}${isToday ? ', today' : ''}: $done of $total habits done',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 46,
                child: Text(
                  weekdayShort[date.weekday - 1],
                  style: text.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isToday ? scheme.primary : scheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: rate.clamp(0.0, 1.0),
                    minHeight: 10,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: isToday ? scheme.primary : scheme.secondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 44,
                child: Text(
                  '$done/$total',
                  textAlign: TextAlign.right,
                  style: text.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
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
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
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
            const SizedBox(height: 12),
            Text(
              value,
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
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
    required this.weeklyDone,
    required this.streak,
  });

  final Habit habit;
  final int weeklyDone;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final String streakLabel = streak == 1 ? '1 day streak' : '$streak day streak';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ExcludeSemantics(
                    child: Text(habit.emoji, style: const TextStyle(fontSize: 22)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        streak > 0
                            ? '$weeklyDone of 7 days · $streakLabel'
                            : '$weeklyDone of 7 days this week',
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (weeklyDone / 7).clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyProgress extends StatelessWidget {
  const _EmptyProgress({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: <Widget>[
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.insights_rounded,
                size: 32,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Your progress will grow here',
              textAlign: TextAlign.center,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Add a habit and check it off each day to see your week at a glance.',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add a habit'),
            ),
          ],
        ),
      ),
    );
  }
}
