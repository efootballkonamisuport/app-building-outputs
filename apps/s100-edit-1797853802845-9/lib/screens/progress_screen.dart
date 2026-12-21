import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_widgets.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
  });

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return CustomScrollView(
      key: const PageStorageKey<String>('progress-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Progress')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              if (store.isEmpty)
                EmptyStateCard(
                  icon: Icons.insights_rounded,
                  title: 'Your progress will take shape here',
                  message:
                      'Add a habit and check in each day to see your week grow.',
                  actionLabel: 'Create a habit',
                  onAction: () => showHabitEditor(context, store),
                )
              else ...<Widget>[
                _WeekSummaryCard(store: store),
                const SizedBox(height: 16),
                _StatsRow(store: store),
                const SizedBox(height: 16),
                _WeekChartCard(store: store),
                const SizedBox(height: 24),
                Text(
                  'Habits this week',
                  style: textTheme.titleLarge?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                ...store.habits.map(
                  (Habit habit) => Padding(
                    key: ValueKey<String>('week-row-${habit.id}'),
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _HabitWeekCard(habit: habit, store: store),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(Icons.eco_rounded, size: 20, color: scheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Small steps add up. Keep showing up for yourself.',
                        style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _WeekSummaryCard extends StatelessWidget {
  const _WeekSummaryCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final onContainer = scheme.onPrimaryContainer;
    final rate = store.weekRate;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.date_range_rounded, size: 20, color: onContainer),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'This week',
                  style: textTheme.titleMedium?.copyWith(
                    color: onContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '${(rate * 100).round()}%',
            style: textTheme.displayMedium?.copyWith(
              color: onContainer,
              fontWeight: FontWeight.w800,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${store.weekCompletions} of ${store.weekPossible} check-ins complete',
            style: textTheme.bodyLarge?.copyWith(
              color: onContainer.withValues(alpha: 0.86),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: rate,
              minHeight: 10,
              color: scheme.primary,
              backgroundColor: onContainer.withValues(alpha: 0.14),
              semanticsLabel: 'Weekly check-ins',
              semanticsValue: '${(rate * 100).round()}%',
            ),
          ),
          const SizedBox(height: 10),
          Text(
            formatWeekRange(store.lastSevenDays),
            style: textTheme.bodySmall?.copyWith(color: onContainer.withValues(alpha: 0.78)),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.habitPalette;
    final done = store.completedToday;
    final total = store.totalHabits;
    final remaining = total - done;
    final leader = store.streakLeader;
    final leaderStreak = leader == null ? 0 : store.currentStreak(leader);
    final streakValue =
        leaderStreak == 0 ? '0 days' : '$leaderStreak ${leaderStreak == 1 ? 'day' : 'days'}';
    final streakSupporting = leader == null ? 'Starts with one check-in' : leader.name;
    final todaySupporting = remaining == 0
        ? 'All done for today'
        : '$remaining to go today';

    final List<Widget> cards = <Widget>[
      _StatCard(
        icon: Icons.task_alt_rounded,
        accent: scheme.primary,
        label: 'Today',
        value: '$done of $total',
        supporting: todaySupporting,
      ),
      _StatCard(
        icon: Icons.local_fire_department_rounded,
        accent: palette.streak,
        label: 'Best streak',
        value: streakValue,
        supporting: streakSupporting,
      ),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth < 300) {
          return Column(
            children: <Widget>[
              cards[0],
              const SizedBox(height: 12),
              cards[1],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(child: cards[0]),
              const SizedBox(width: 12),
              Expanded(child: cards[1]),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.accent,
    required this.label,
    required this.value,
    required this.supporting,
  });

  final IconData icon;
  final Color accent;
  final String label;
  final String value;
  final String supporting;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 20, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: textTheme.titleSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: textTheme.headlineSmall?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            supporting,
            style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _WeekChartCard extends StatelessWidget {
  const _WeekChartCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Last 7 days',
            style: textTheme.titleMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formatWeekRange(store.lastSevenDays),
            style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 164,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: store.lastSevenDays
                  .map((DateTime day) => Expanded(child: _DayBar(day: day, store: store)))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.store,
  });

  final DateTime day;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final total = store.totalHabits;
    final count = store.completionsOn(day);
    final ratio = total == 0 ? 0.0 : count / total;
    final isToday = dateKey(day) == dateKey(store.today);

    final Color barColor;
    if (count == 0) {
      barColor = isToday
          ? scheme.primary.withValues(alpha: 0.32)
          : scheme.outlineVariant.withValues(alpha: 0.55);
    } else {
      barColor = isToday ? scheme.primary : scheme.primary.withValues(alpha: 0.34);
    }

    return Semantics(
      label:
          '${weekdayName(day)}: $count of $total habits complete${isToday ? ', today' : ''}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          children: <Widget>[
            Expanded(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double minHeight = constraints.maxHeight * 0.06;
                  final double height = ratio <= 0
                      ? minHeight
                      : (constraints.maxHeight * ratio)
                          .clamp(minHeight, constraints.maxHeight)
                          .toDouble();
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      width: double.infinity,
                      height: height,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Container(
              constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isToday ? scheme.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                weekdayInitial(day),
                style: textTheme.labelMedium?.copyWith(
                  color: isToday ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitWeekCard extends StatelessWidget {
  const _HabitWeekCard({
    required this.habit,
    required this.store,
  });

  final Habit habit;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final count = store.weeklyCount(habit);
    final days = store.lastSevenDays;
    final today = store.today;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              HabitEmojiTile(habit: habit, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  habit.name,
                  style: textTheme.titleMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$count of 7',
                style: textTheme.titleSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Semantics(
            label: '${habit.name}: $count of 7 days complete this week',
            excludeSemantics: true,
            child: Row(
              children: <Widget>[
                for (int index = 0; index < days.length; index++) ...<Widget>[
                  if (index > 0) const SizedBox(width: 6),
                  Expanded(
                    child: _WeekSegment(
                      done: habit.isCompletedOn(days[index]),
                      isToday: dateKey(days[index]) == dateKey(today),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekSegment extends StatelessWidget {
  const _WeekSegment({
    required this.done,
    required this.isToday,
  });

  final bool done;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 10,
      decoration: BoxDecoration(
        color: done
            ? scheme.primary
            : (isToday
                ? scheme.primary.withValues(alpha: 0.12)
                : scheme.outlineVariant.withValues(alpha: 0.45)),
        borderRadius: BorderRadius.circular(6),
        border: !done && isToday
            ? Border.all(color: scheme.primary.withValues(alpha: 0.65), width: 1.5)
            : null,
      ),
    );
  }
}
