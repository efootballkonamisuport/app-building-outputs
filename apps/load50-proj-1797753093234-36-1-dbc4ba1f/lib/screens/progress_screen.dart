import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_widgets.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _createHabit(BuildContext context) async {
    final saved = await showHabitEditor(context, store);
    if (!context.mounted || saved == null) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${saved.name} added to your checklist.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final children = <Widget>[];

    if (store.isEmpty) {
      children.add(
        EmptyState(
          icon: Icons.show_chart_rounded,
          title: 'Nothing to chart yet',
          message:
              'Add your first habit and check it off on Today. Your weekly bars and streaks will appear here.',
          actionLabel: 'Create a habit',
          onAction: () => _createHabit(context),
        ),
      );
    } else {
      children.add(_WeekSummaryCard(store: store));
      children.add(
        SectionHeader(
          title: 'Streaks by habit',
          trailing: '${store.totalCount} '
              '${store.totalCount == 1 ? 'habit' : 'habits'}',
          padding: const EdgeInsets.fromLTRB(4, 24, 4, 12),
        ),
      );
      for (final habit in store.habits) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _HabitStreakCard(habit: habit, store: store),
          ),
        );
      }
      children.add(const SizedBox(height: 4));
      children.add(
        Text(
          'Every check-in adds a little momentum. Keep going at your own pace.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      );
    }

    return CustomScrollView(
      primary: false,
      slivers: <Widget>[
        const SliverAppBar.large(
          title: Text('Progress'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverList.list(children: children),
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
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
                      'LAST 7 DAYS',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${store.weeklyPercent}%',
                      style: theme.textTheme.headlineLarge?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w800,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${store.weeklyCompleted} of ${store.weeklyPossible} check-ins',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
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
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.show_chart_rounded,
                  size: 28,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _WeekBarChart(store: store),
          const SizedBox(height: 12),
          Text(
            'Each bar shows the share of habits you completed that day.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekBarChart extends StatelessWidget {
  const _WeekBarChart({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final days = store.lastSevenDays;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        for (var index = 0; index < days.length; index++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: _DayBar(
                day: days[index],
                summary: store.summaryFor(days[index]),
                isToday: index == days.length - 1,
              ),
            ),
          ),
      ],
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.summary,
    required this.isToday,
  });

  final DateTime day;
  final DaySummary summary;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ratio = summary.ratio.clamp(0.0, 1.0).toDouble();
    final barColor =
        isToday ? scheme.primary : scheme.primary.withValues(alpha: 0.45);
    final dayColor = isToday ? scheme.primary : scheme.onSurfaceVariant;

    return Semantics(
      label: '${weekdayLabel(day)}: ${summary.completed} of '
          '${summary.total} habits complete${isToday ? ', today' : ''}',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            height: 88,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOutCubic,
                        height: constraints.maxHeight * ratio,
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            narrowWeekdayLabel(day),
            style: theme.textTheme.labelSmall?.copyWith(
              color: dayColor,
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: isToday ? scheme.primaryContainer : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${day.day}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: isToday
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitStreakCard extends StatelessWidget {
  const _HabitStreakCard({required this.habit, required this.store});

  final Habit habit;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final current = store.currentStreak(habit);
    final best = store.bestStreak(habit);
    final weekDone = store.completedInLastSevenDays(habit);
    final activeDays = store.lastSevenDays
        .where((day) => !habit.createdAt.isAfter(day))
        .length;
    final streakChipLabel = current == 0
        ? 'No streak'
        : current == 1
            ? '1 day'
            : '$current days';
    final bestLabel = best == 0
        ? 'No best streak yet'
        : 'Best: $best ${best == 1 ? 'day' : 'days'}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 280;
          final heading = Row(
            children: <Widget>[
              HabitGlyph(habit: habit, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      habit.period.label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (!compact) ...<Widget>[
                const SizedBox(width: 8),
                StatChip(
                  icon: Icons.local_fire_department_rounded,
                  label: streakChipLabel,
                  background: habit.accent.container(brightness),
                  foreground: habit.accent.onContainer(brightness),
                ),
              ],
            ],
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              heading,
              if (compact) ...<Widget>[
                const SizedBox(height: 10),
                StatChip(
                  icon: Icons.local_fire_department_rounded,
                  label: streakChipLabel,
                  background: habit.accent.container(brightness),
                  foreground: habit.accent.onContainer(brightness),
                ),
              ],
              const SizedBox(height: 14),
              _WeekDots(
                days: store.lastSevenDays,
                habit: habit,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 4,
                children: <Widget>[
                  _MiniStat(
                    icon: Icons.check_circle_outline_rounded,
                    label: '$weekDone of $activeDays '
                        '${activeDays == 1 ? 'day' : 'days'} done',
                  ),
                  _MiniStat(
                    icon: Icons.emoji_events_outlined,
                    label: bestLabel,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WeekDots extends StatelessWidget {
  const _WeekDots({required this.days, required this.habit});

  final List<DateTime> days;
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    return Row(
      children: <Widget>[
        for (var index = 0; index < days.length; index++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Semantics(
                label: '${weekdayLabel(days[index])}: '
                    '${habit.isCompletedOn(days[index]) ? 'completed' : 'not completed'}',
                excludeSemantics: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      height: 10,
                      decoration: BoxDecoration(
                        color: habit.isCompletedOn(days[index])
                            ? habit.accent.marker(brightness)
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: habit.isCompletedOn(days[index])
                              ? Colors.transparent
                              : scheme.outlineVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      narrowWeekdayLabel(days[index]),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: index == days.length - 1
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                        fontWeight: index == days.length - 1
                            ? FontWeight.w800
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
