import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_tracker_controller.dart';
import '../utils/date_formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_glyph.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({
    super.key,
    required this.controller,
    required this.onAddHabit,
    required this.onGoToToday,
  });

  final HabitTrackerController controller;
  final VoidCallback onAddHabit;
  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final List<Habit> habits = controller.habits;
        final WeeklyOverview week = controller.recentWeek;
        final int bestStreak = controller.bestStreak;
        return CustomScrollView(
          key: const PageStorageKey<String>('insights-scroll'),
          slivers: <Widget>[
            SliverAppBar.large(
              title: const Text('Insights'),
              actions: <Widget>[
                if (habits.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: FilledButton.icon(
                      key: const Key('insights-check-in'),
                      onPressed: onGoToToday,
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: const Text('Check in'),
                    ),
                  ),
              ],
            ),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'See your rhythm take shape',
                  message: 'Once you add a habit and start checking in, your '
                      'seven-day chart and streaks will appear here.',
                  actionLabel: 'Add a habit',
                  actionKey: const Key('insights-empty-add'),
                  onAction: onAddHabit,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                sliver: SliverList.list(
                  children: <Widget>[
                    _WeeklyRhythmCard(week: week),
                    const SizedBox(height: 16),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Expanded(
                            child: _MetricCard(
                              key: const Key('metric-best-streak'),
                              icon: Icons.emoji_events_rounded,
                              iconBackground: Theme.of(context)
                                  .colorScheme
                                  .tertiaryContainer,
                              iconColor: Theme.of(context)
                                  .colorScheme
                                  .onTertiaryContainer,
                              label: 'Best streak',
                              value: '$bestStreak',
                              caption: bestStreak == 1
                                  ? 'day in a row'
                                  : 'days in a row',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _MetricCard(
                              key: const Key('metric-completion'),
                              icon: Icons.trending_up_rounded,
                              iconBackground: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer,
                              iconColor: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                              label: 'Completion',
                              value: '${week.percent}%',
                              caption:
                                  '${week.completed} of ${week.due} check-ins',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'By habit',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Last 7 days',
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (int i = 0; i < habits.length; i++) ...<Widget>[
                      _HabitInsightCard(
                        key: ValueKey<String>('habit-insight-${habits[i].id}'),
                        habit: habits[i],
                        summary: controller.weekSummaryFor(habits[i].id),
                        streak: controller.currentStreak(habits[i].id),
                      ),
                      if (i != habits.length - 1) const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _WeeklyRhythmCard extends StatelessWidget {
  const _WeeklyRhythmCard({required this.week});

  final WeeklyOverview week;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime start = week.days.first.date;
    final DateTime end = week.days.last.date;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'Daily rhythm',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatDayRange(start, end),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.date_range_rounded,
                  size: 20,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = 0; i < week.days.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: _DayBar(
                        day: week.days[i],
                        isToday: i == week.days.length - 1,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Habits completed',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Color.alphaBlend(
                    scheme.primaryContainer.withValues(alpha: 0.8),
                    scheme.surfaceContainerLow,
                  ),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Today',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day, required this.isToday});

  final DaySummary day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String semanticLabel = day.due == 0
        ? '${weekdayName(day.date)}, ${monthName(day.date)} ${day.date.day}'
            '${isToday ? ', today' : ''}: no habits tracked yet'
        : '${weekdayName(day.date)}, ${monthName(day.date)} ${day.date.day}'
            '${isToday ? ', today' : ''}: ${day.completed} of ${day.due} '
            'habits complete';

    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(0, 10, 0, 6),
        decoration: BoxDecoration(
          color: isToday
              ? Color.alphaBlend(
                  scheme.primaryContainer.withValues(alpha: 0.55),
                  scheme.surfaceContainerLow,
                )
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: <Widget>[
            Expanded(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  const double barWidth = 18;
                  final double trackHeight = constraints.maxHeight;
                  return Stack(
                    alignment: Alignment.bottomCenter,
                    children: <Widget>[
                      Container(
                        width: barWidth,
                        height: trackHeight,
                        decoration: BoxDecoration(
                          color: isToday
                              ? scheme.surface.withValues(alpha: 0.65)
                              : scheme.surfaceContainerHighest.withValues(
                                  alpha: 0.8,
                                ),
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          begin: 0,
                          end: day.due == 0 ? 0 : day.ratio.clamp(0.0, 1.0),
                        ),
                        duration: const Duration(milliseconds: 550),
                        curve: Curves.easeOutCubic,
                        builder: (
                          BuildContext context,
                          double value,
                          Widget? _,
                        ) {
                          final double height = day.due == 0
                              ? 0
                              : (trackHeight * value).clamp(6.0, trackHeight);
                          return Container(
                            width: barWidth,
                            height: height,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: BorderRadius.circular(9),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weekdayShort(day.date),
              style: theme.textTheme.labelMedium?.copyWith(
                color: isToday
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isToday ? scheme.primary : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    super.key,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.caption,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              ExcludeSemantics(
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 19, color: iconColor),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitInsightCard extends StatelessWidget {
  const _HabitInsightCard({
    super.key,
    required this.habit,
    required this.summary,
    required this.streak,
  });

  final Habit habit;
  final HabitWeekSummary summary;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int percent = summary.percent;
    final String streakText = streak > 0
        ? ', $streak day${streak == 1 ? '' : 's'} current streak'
        : '';
    final String semanticLabel =
        '${habit.name}, ${summary.completed} of ${summary.due} check-ins '
        'in the last 7 days$streakText, $percent percent';

    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          children: <Widget>[
            HabitGlyph(habit: habit, size: 46),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    habit.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${summary.completed} of ${summary.due} check-ins',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: summary.ratio.clamp(0.0, 1.0),
                      minHeight: 6,
                      color: scheme.primary,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$percent%',
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
