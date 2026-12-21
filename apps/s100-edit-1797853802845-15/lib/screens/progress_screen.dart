import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_tracker_model.dart';
import '../state/tracker_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final model = TrackerScope.of(context);
    final habits = model.habits;
    final week = model.lastDays(7);
    final sortedHabits = List<Habit>.from(habits)
      ..sort((a, b) => model.streakFor(b).compareTo(model.streakFor(a)));

    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(pinned: true, title: Text('Progress')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                'A gentle look at the last seven days. Progress is a direction, not a perfect score.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'TODAY',
                      value: '${(model.todayProgress * 100).round()}%',
                      caption: habits.isEmpty
                          ? 'No habits yet'
                          : '${model.completedToday} of ${habits.length} done',
                      icon: Icons.today_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'CHECK-IN STREAK',
                      value: '${model.dayStreak}',
                      caption: model.dayStreak == 1
                          ? 'day in a row'
                          : 'days in a row',
                      icon: Icons.local_fire_department_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _WeekChart(
                days: week,
                weeklyProgress: model.weeklyProgress,
                weeklyCompleted: model.weeklyCompleted,
                weeklyPossible: model.weeklyPossible,
              ),
              const SizedBox(height: 28),
              Text(
                'Habit streaks',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (sortedHabits.isEmpty)
                const EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'Nothing to chart yet',
                  message: 'Add a habit and your daily check-ins will start showing up here.',
                )
              else
                _StreakList(habits: sortedHabits, model: model),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => openHabitEditor(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add a habit'),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.caption,
    required this.icon,
  });

  final String label;
  final String value;
  final String caption;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: scheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            caption,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({
    required this.days,
    required this.weeklyProgress,
    required this.weeklyCompleted,
    required this.weeklyPossible,
  });

  final List<DayProgress> days;
  final double weeklyProgress;
  final int weeklyCompleted;
  final int weeklyPossible;

  static const _weekdayLetters = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Last 7 days',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                weeklyPossible == 0
                    ? 'No data yet'
                    : '${(weeklyProgress * 100).round()}%',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            weeklyPossible == 0
                ? 'Your chart starts with a habit.'
                : '$weeklyCompleted of $weeklyPossible check-ins complete',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 148,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final day in days)
                  Expanded(
                    child: _DayBar(
                      day: day,
                      letter: _weekdayLetters[(day.date.weekday - 1) % 7],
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
  const _DayBar({required this.day, required this.letter});

  final DayProgress day;
  final String letter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final success = successColor(scheme);
    final barColor = day.total == 0 || day.completed == 0
        ? scheme.surfaceContainerHighest
        : day.completed >= day.total
        ? success
        : scheme.primary;
    final dateLabel = MaterialLocalizations.of(context)
        .formatMediumDate(day.date);

    return Semantics(
      label: '$dateLabel, ${day.completed} of ${day.total} habits complete',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final ratio = day.ratio == 0 ? 0.04 : day.ratio;
                  final barHeight = (constraints.maxHeight * ratio).clamp(
                    6.0,
                    constraints.maxHeight,
                  );
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      height: barHeight,
                      width: constraints.maxWidth * 0.56,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              letter,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakList extends StatelessWidget {
  const _StreakList({required this.habits, required this.model});

  final List<Habit> habits;
  final HabitTrackerModel model;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var index = 0; index < habits.length; index++) ...[
            if (index > 0) const Divider(indent: 16, endIndent: 16),
            _StreakRow(
              habit: habits[index],
              streak: model.streakFor(habits[index]),
            ),
          ],
        ],
      ),
    );
  }
}

class _StreakRow extends StatelessWidget {
  const _StreakRow({required this.habit, required this.streak});

  final Habit habit;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = habitAccentColor(habit.toneIndex, scheme);
    final container = habitContainerColor(habit.toneIndex, scheme);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: container,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(habit.icon, size: 22, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              habit.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.local_fire_department_rounded,
            size: 20,
            color: streak == 0 ? scheme.onSurfaceVariant : accent,
          ),
          const SizedBox(width: 3),
          Text(
            '$streak',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
