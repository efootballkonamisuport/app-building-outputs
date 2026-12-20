import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../state/habit_store_scope.dart';
import '../utils/date_helpers.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.onOpenChecklist});

  final VoidCallback onOpenChecklist;

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitStoreScope.of(context);
    final List<Habit> habits = store.habits;

    if (habits.isEmpty) {
      return CustomScrollView(
        slivers: <Widget>[
          _buildAppBar(context),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: EmptyState(
                icon: Icons.insights_rounded,
                title: 'Your weekly rhythm starts here',
                message:
                    'Create a habit and check it off as you go. A seven-day view and your current streaks will show up on this page.',
                actionLabel: 'Create a habit',
                onAction: () => showHabitEditorSheet(context),
              ),
            ),
          ),
        ],
      );
    }

    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<DateTime> week = store.lastSevenDays;
    final double consistency = store.weeklyConsistency;
    final int percent = (consistency * 100).round();

    final List<Widget> children = <Widget>[
      _ConsistencyCard(
        percent: percent,
        completed: store.weeklyCompleted,
        possible: store.weeklyPossible,
        consistency: consistency,
      ),
      const SizedBox(height: 16),
      _WeekChartCard(store: store, days: week),
      const SizedBox(height: 24),
      Semantics(
        header: true,
        child: Text(
          'Habit streaks',
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: scheme.onSurface,
          ),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'Keep a run going, one day at a time.',
        style: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 12),
      for (int index = 0; index < habits.length; index++) ...<Widget>[
        if (index > 0) const SizedBox(height: 8),
        _StreakCard(
          habit: habits[index],
          streak: store.currentStreak(habits[index].id),
          weekCount: store.weeklyCountFor(habits[index].id),
        ),
      ],
      const SizedBox(height: 24),
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: onOpenChecklist,
          icon: const Icon(Icons.checklist_rounded),
          label: const Text('Open daily checklist'),
        ),
      ),
    ];

    return CustomScrollView(
      slivers: <Widget>[
        _buildAppBar(context),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(children: children),
        ),
      ],
    );
  }

  SliverAppBar _buildAppBar(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SliverAppBar.large(
      pinned: true,
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: const Text('Progress'),
    );
  }
}

class _ConsistencyCard extends StatelessWidget {
  const _ConsistencyCard({
    required this.percent,
    required this.completed,
    required this.possible,
    required this.consistency,
  });

  final int percent;
  final int completed;
  final int possible;
  final double consistency;

  String get _message {
    if (consistency >= 1) {
      return 'A full week of check-ins. Wonderful work.';
    }
    if (consistency >= 0.7) {
      return 'Strong week. Keep the rhythm steady.';
    }
    if (consistency >= 0.4) {
      return 'You are building momentum.';
    }
    if (consistency > 0) {
      return 'Every check-in adds up.';
    }
    return 'One check-in is all it takes to begin.';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Weekly consistency',
                      style: textTheme.titleMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '$percent%',
                      style: textTheme.displaySmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.insights_rounded,
                  color: scheme.onPrimary,
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$completed of $possible check-ins complete',
            style: textTheme.bodyLarge?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _message,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: consistency,
            minHeight: 10,
            color: scheme.primary,
            backgroundColor: scheme.onPrimaryContainer.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
          ),
        ],
      ),
    );
  }
}

class _WeekChartCard extends StatelessWidget {
  const _WeekChartCard({required this.store, required this.days});

  final HabitStore store;
  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Daily check-ins',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'How many habits you checked off each day.',
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (int index = 0; index < days.length; index++) ...<Widget>[
                if (index > 0) const SizedBox(width: 6),
                Expanded(
                  child: _DayBar(
                    store: store,
                    day: days[index],
                    today: store.today,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.store,
    required this.day,
    required this.today,
  });

  final HabitStore store;
  final DateTime day;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int total = store.habits.length;
    final int done = store.completedOn(day);
    final double ratio = total == 0 ? 0 : done / total;
    final bool isToday = isSameDay(day, today);
    final bool isZero = done == 0;
    final String dayInitial = weekdayInitials[day.weekday - 1];
    final String dayName = weekdayNames[day.weekday - 1];
    final Color barColor = isZero
        ? scheme.outlineVariant
        : (isToday ? scheme.primary : scheme.primary.withValues(alpha: 0.48));

    return Semantics(
      label:
          '${isToday ? 'Today, ' : ''}$dayName, ${day.day}: $done of $total habits checked off',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              '$done',
              style: textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 84,
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double barHeight = isZero
                      ? 5
                      : (constraints.maxHeight * ratio)
                          .clamp(8.0, constraints.maxHeight)
                          .toDouble();
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      width: 22,
                      height: barHeight,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
              decoration: BoxDecoration(
                color: isToday ? scheme.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    dayInitial,
                    style: textTheme.labelSmall?.copyWith(
                      color: isToday
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${day.day}',
                    style: textTheme.labelLarge?.copyWith(
                      color: isToday
                          ? scheme.onPrimaryContainer
                          : scheme.onSurface,
                      fontWeight: FontWeight.w800,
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

class _StreakCard extends StatelessWidget {
  const _StreakCard({
    required this.habit,
    required this.streak,
    required this.weekCount,
  });

  final Habit habit;
  final int streak;
  final int weekCount;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool hasStreak = streak > 0;
    final Color pillForeground =
        hasStreak ? scheme.onTertiaryContainer : scheme.onSurfaceVariant;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              habit.icon,
              size: 24,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  habit.name,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: hasStreak
                        ? scheme.tertiaryContainer
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 16,
                        color: pillForeground,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          hasStreak
                              ? '$streak-day streak'
                              : 'Start a streak today',
                          style: textTheme.labelMedium?.copyWith(
                            color: pillForeground,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: (weekCount / 7).clamp(0.0, 1.0).toDouble(),
                  minHeight: 8,
                  color: scheme.primary,
                  backgroundColor: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                const SizedBox(height: 6),
                Text(
                  '$weekCount of 7 days checked off',
                  style: textTheme.bodySmall?.copyWith(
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
