import 'package:flutter/material.dart';

import 'habit_dates.dart';
import 'habit_tracker_controller.dart';
import 'models.dart';
import 'shared_widgets.dart';

class InsightsPage extends StatelessWidget {
  const InsightsPage({
    super.key,
    required this.controller,
    required this.onGoToToday,
  });

  final HabitTrackerController controller;
  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) {
        final bool hasHabits = controller.hasHabits;

        return CustomScrollView(
          key: const PageStorageKey<String>('insights-scroll'),
          primary: false,
          slivers: <Widget>[
            SliverAppBar.large(
              title: const Text('Insights'),
              actions: <Widget>[
                if (hasHabits)
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: FilledButton.icon(
                      onPressed: onGoToToday,
                      icon: const Icon(Icons.checklist_rounded),
                      label: const Text('Today'),
                    ),
                  ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  if (!hasHabits)
                    EmptyState(
                      icon: Icons.insights_rounded,
                      title: 'Your progress will bloom here',
                      message:
                          'Add a habit and check in for a few days. Weekly progress, streaks and patterns will show up on this page.',
                      action: FilledButton.icon(
                        onPressed: onGoToToday,
                        icon: const Icon(Icons.today_rounded),
                        label: const Text('Go to today'),
                      ),
                    )
                  else ...<Widget>[
                    _WeeklyOverviewCard(controller: controller),
                    const SizedBox(height: 16),
                    _WeekAtAGlanceCard(controller: controller),
                    const SizedBox(height: 16),
                    _WeeklyChartCard(controller: controller),
                    const SizedBox(height: 16),
                    _ConsistencyCard(controller: controller),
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

class _WeeklyOverviewCard extends StatelessWidget {
  const _WeeklyOverviewCard({required this.controller});

  final HabitTrackerController controller;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int percent = (controller.weekProgress * 100).round();

    return Container(
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.insights_rounded, color: scheme.onPrimary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'THIS WEEK',
                      style: textTheme.labelMedium?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '$percent% complete',
                        style: textTheme.headlineSmall?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${controller.weekCheckIns} of ${controller.weekPossible} check-ins over the last 7 days.',
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: controller.weekProgress,
              minHeight: 10,
              backgroundColor:
                  scheme.onPrimaryContainer.withValues(alpha: 0.14),
              color: scheme.primary,
              semanticsLabel: 'Weekly progress',
              semanticsValue: '$percent',
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekAtAGlanceCard extends StatelessWidget {
  const _WeekAtAGlanceCard({required this.controller});

  final HabitTrackerController controller;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int bestStreak = controller.bestStreakOverall();

    return Container(
      decoration: appCardDecoration(scheme),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Week at a glance', style: textTheme.titleMedium),
          const SizedBox(height: 12),
          _GlanceRow(
            icon: Icons.check_circle_outline_rounded,
            label: 'Check-ins',
            value: '${controller.weekCheckIns} of ${controller.weekPossible}',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(),
          ),
          _GlanceRow(
            icon: Icons.auto_awesome_rounded,
            label: 'Perfect days',
            value: '${controller.perfectDays}',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(),
          ),
          _GlanceRow(
            icon: Icons.local_fire_department_rounded,
            label: 'Best streak',
            value: '$bestStreak day${bestStreak == 1 ? '' : 's'}',
          ),
        ],
      ),
    );
  }
}

class _GlanceRow extends StatelessWidget {
  const _GlanceRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: scheme.onSecondaryContainer),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: <Widget>[
              Text(
                label,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value,
                style: textTheme.titleMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeeklyChartCard extends StatelessWidget {
  const _WeeklyChartCard({required this.controller});

  final HabitTrackerController controller;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int percent = (controller.weekProgress * 100).round();
    final int total = controller.totalHabits;

    return Container(
      decoration: appCardDecoration(scheme),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text('Last 7 days', style: textTheme.titleMedium),
              ),
              const SizedBox(width: 8),
              Text(
                '$percent%',
                style: textTheme.labelLarge?.copyWith(color: scheme.primary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 190,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final DateTime day in controller.recentDays)
                  Expanded(
                    child: _DayBar(
                      day: day,
                      done: controller.completedCount(day),
                      total: total,
                      isToday: day == controller.today,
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

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.done,
    required this.total,
    required this.isToday,
  });

  final DateTime day;
  final int done;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final double progress = total == 0 ? 0 : done / total;
    final bool complete = total > 0 && done == total;
    final Color barColor = isToday
        ? scheme.primary
        : complete
            ? successColor(scheme)
            : scheme.primary.withValues(alpha: 0.55);

    return Semantics(
      label: '${weekdayName(day)}, ${monthName(day)} ${day.day}: '
          '$done of $total habits complete',
      excludeSemantics: true,
      child: Column(
        children: <Widget>[
          Expanded(
            child: Center(
              child: SizedBox(
                width: 24,
                child: Container(
                  alignment: Alignment.bottomCenter,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: FractionallySizedBox(
                    heightFactor: progress.clamp(0.0, 1.0),
                    widthFactor: 1,
                    alignment: Alignment.bottomCenter,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              isToday ? 'Today' : weekdayShort(day),
              style: textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$done/$total',
              style: textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsistencyCard extends StatelessWidget {
  const _ConsistencyCard({required this.controller});

  final HabitTrackerController controller;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<Habit> habits = controller.habits;

    return Container(
      decoration: appCardDecoration(scheme),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Habit consistency', style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Check-ins over the last 7 days.',
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          for (var index = 0; index < habits.length; index++) ...<Widget>[
            _HabitConsistencyRow(
              habit: habits[index],
              weekDone: controller.weekCompletedFor(habits[index].id),
              streak: controller.currentStreak(habits[index].id),
              best: controller.bestStreak(habits[index].id),
            ),
            if (index < habits.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(),
              ),
          ],
        ],
      ),
    );
  }
}

class _HabitConsistencyRow extends StatelessWidget {
  const _HabitConsistencyRow({
    required this.habit,
    required this.weekDone,
    required this.streak,
    required this.best,
  });

  final Habit habit;
  final int weekDone;
  final int streak;
  final int best;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool perfectWeek = weekDone == 7;
    final String streakLabel = streak > 0
        ? '$streak-day streak'
        : 'Best: $best day${best == 1 ? '' : 's'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            HabitIconBadge(icon: habit.icon, tone: habit.tone, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(habit.name, style: textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Wrap(
                    spacing: 8,
                    runSpacing: 2,
                    children: <Widget>[
                      Text(
                        '$weekDone of 7 days',
                        style: textTheme.bodySmall?.copyWith(
                          color: perfectWeek
                              ? successColor(scheme)
                              : scheme.onSurfaceVariant,
                          fontWeight:
                              perfectWeek ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      Text(
                        streakLabel,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: weekDone / 7,
            minHeight: 8,
            backgroundColor: scheme.surfaceContainerHighest,
            color: perfectWeek ? successColor(scheme) : scheme.primary,
            semanticsLabel: '${habit.name} consistency',
            semanticsValue: '$weekDone',
          ),
        ),
      ],
    );
  }
}
