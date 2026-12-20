import 'package:flutter/material.dart';

import 'add_habit_sheet.dart';
import 'habit.dart';
import 'theme.dart';
import 'widgets.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final habits = store.habits;
        final week = store.lastSevenDays(now);
        final weekPercent = (store.weekCompletion(now) * 100).round();

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              title: const Text('Progress'),
              actions: [
                IconButton(
                  onPressed: () => showAddHabitSheet(context, store),
                  tooltip: 'Add habit',
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.insights_rounded,
                      title: 'No progress yet',
                      message:
                          'Add a habit and check it off to see your week here.',
                      actionLabel: 'Add habit',
                      onAction: () => showAddHabitSheet(context, store),
                    )
                  else ...[
                    Text(
                      'Last 7 days',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'How often you checked in each day.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _WeekChart(days: week),
                    const SizedBox(height: 24),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final twoColumns = constraints.maxWidth >= 340;
                        final cardWidth = twoColumns
                            ? (constraints.maxWidth - 12) / 2
                            : constraints.maxWidth;
                        return Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            SizedBox(
                              width: cardWidth,
                              child: _StatCard(
                                icon: Icons.local_fire_department_rounded,
                                value: '${store.longestStreak}',
                                label: 'Longest streak',
                                unit: 'days',
                              ),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: _StatCard(
                                icon: Icons.task_alt_rounded,
                                value: '${store.totalCheckIns}',
                                label: 'Total check-ins',
                              ),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: _StatCard(
                                icon: Icons.calendar_month_rounded,
                                value: '$weekPercent%',
                                label: 'This week',
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Current streaks',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final habit in store.habitsByStreak(now))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _StreakRow(habit: habit, now: now),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      'Streaks count consecutive days up to today.',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.days});

  final List<DayProgress> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: SizedBox(
        height: 180,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final day in days)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Semantics(
                    label:
                        '${weekdayLong[day.day.weekday - 1]}: ${day.done} of ${day.total} complete',
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final heightFactor =
                                  day.ratio <= 0 ? 0.04 : day.ratio;
                              return Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: heightFactor,
                                  widthFactor: 0.6,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: day.isToday
                                          ? scheme.primary
                                          : scheme.primary.withValues(
                                              alpha: 0.42,
                                            ),
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(6),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          day.label,
                          style: textTheme.labelSmall?.copyWith(
                            color: day.isToday
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                            fontWeight:
                                day.isToday ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${day.done}',
                          style: textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    this.unit,
  });

  final IconData icon;
  final String value;
  final String label;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: scheme.primary),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              text: value,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              children: [
                if (unit != null)
                  TextSpan(
                    text: ' $unit',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakRow extends StatelessWidget {
  const _StreakRow({required this.habit, required this.now});

  final Habit habit;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final streak = habit.currentStreak(now);
    final accent = habitAccentColor(habit.accentIndex, scheme.brightness);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          HabitSymbol(
            emoji: habit.emoji,
            accentIndex: habit.accentIndex,
            size: 40,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              habit.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: habitAccentSurface(habit.accentIndex, scheme),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  streak > 0
                      ? Icons.local_fire_department_rounded
                      : Icons.timelapse_rounded,
                  size: 16,
                  color: streak > 0 ? accent : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  streak > 0 ? '$streak' : '0',
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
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
