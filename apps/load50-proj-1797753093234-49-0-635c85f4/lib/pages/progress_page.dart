import 'package:flutter/material.dart';

import '../habit_composer.dart';
import '../habit_store.dart';
import '../shared.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final habits = store.habits;
    if (habits.isEmpty) {
      return CustomScrollView(
        slivers: [
          const SliverAppBar.large(title: Text('Progress')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: [
                EmptyState(
                  icon: Icons.insights_outlined,
                  title: 'Your progress starts here',
                  message:
                      'Add a habit and check it off to see your weekly rhythm.',
                  actionLabel: 'Create a habit',
                  onAction: () => addHabitFlow(context, store),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final days = store.lastSevenDays;
    final totalSlots = days.length * habits.length;
    final totalDone = days.fold<int>(
      0,
      (total, day) => total + store.completedOn(day),
    );
    final rate = totalSlots == 0 ? 0.0 : totalDone / totalSlots;

    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(title: Text('Progress')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: [
              _OverviewCard(
                rate: rate,
                totalDone: totalDone,
                totalSlots: totalSlots,
              ),
              const SizedBox(height: 16),
              _ChartCard(store: store, days: days),
              const SizedBox(height: 24),
              Text(
                'Highlights',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              _StatsGrid(store: store),
            ],
          ),
        ),
      ],
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.rate,
    required this.totalDone,
    required this.totalSlots,
  });

  final double rate;
  final int totalDone;
  final int totalSlots;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final message = rate >= 0.8
        ? 'Strong consistency this week.'
        : rate >= 0.5
            ? 'You are building a steady rhythm.'
            : 'A little progress is still progress.';

    return Card(
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.insights_outlined,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Last 7 days',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$totalDone of $totalSlots check-ins',
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${(rate * 100).round()}%',
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: rate,
                minHeight: 10,
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.primary,
                semanticsLabel: 'Weekly completion',
                semanticsValue: '${(rate * 100).round()}%',
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.store, required this.days});

  final HabitStore store;
  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Daily completion',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  'This week',
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 190,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final day in days)
                    Expanded(
                      child: _CompletionBar(
                        day: day,
                        done: store.completedOn(day),
                        total: store.habits.length,
                        ratio: store.completionFor(day),
                        isToday: sameDay(day, store.today),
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

class _CompletionBar extends StatelessWidget {
  const _CompletionBar({
    required this.day,
    required this.done,
    required this.total,
    required this.ratio,
    required this.isToday,
  });

  final DateTime day;
  final int done;
  final int total;
  final double ratio;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final localizations = MaterialLocalizations.of(context);
    final complete = total > 0 && done == total;
    final success = successColor(context);

    return Semantics(
      label:
          '${localizations.formatMediumDate(day)}, $done of $total habits complete',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final height = ratio <= 0
                      ? 6.0
                      : (constraints.maxHeight * ratio)
                          .clamp(6.0, constraints.maxHeight);
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      width: 24,
                      height: height,
                      decoration: BoxDecoration(
                        color: complete
                            ? success
                            : ratio > 0
                                ? scheme.primary
                                : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                localizations.narrowWeekdays[day.weekday % 7],
                style: textTheme.labelSmall?.copyWith(
                  color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${day.day}',
              style: textTheme.labelSmall?.copyWith(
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

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 12) / 2;
        final bestStreak = store.bestStreak;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _StatCard(
              width: width,
              icon: Icons.local_fire_department_outlined,
              label: 'Best streak',
              value: '$bestStreak ${bestStreak == 1 ? 'day' : 'days'}',
              accent: scheme.tertiary,
            ),
            _StatCard(
              width: width,
              icon: Icons.task_alt,
              label: 'Total check-ins',
              value: '${store.totalCheckIns}',
              accent: scheme.primary,
            ),
            _StatCard(
              width: width,
              icon: Icons.auto_awesome_outlined,
              label: 'Perfect days',
              value: '${store.perfectDays}',
              accent: successColor(context),
            ),
            _StatCard(
              width: width,
              icon: Icons.spa_outlined,
              label: 'Habits',
              value: '${store.habits.length}',
              accent: scheme.secondary,
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final double width;
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      width: width,
      child: Card(
        color: scheme.surfaceContainerLow,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 22, color: accent),
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
