import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker_controller.dart';
import '../utils/date_formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_checklist_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.controller,
    required this.onAddHabit,
  });

  final HabitTrackerController controller;
  final VoidCallback onAddHabit;

  void _toggleHabit(Habit habit) {
    final bool wasDone = controller.isCompleted(habit.id);
    final bool finishesDay = !wasDone && controller.remainingToday <= 1;
    if (finishesDay) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
    controller.toggleHabit(habit.id);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final List<Habit> habits = controller.habits;
        return CustomScrollView(
          key: const PageStorageKey<String>('today-scroll'),
          slivers: <Widget>[
            SliverAppBar.large(
              title: const Text('Today'),
              actions: <Widget>[
                if (habits.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: FilledButton.icon(
                      key: const Key('today-add-habit'),
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add habit'),
                    ),
                  ),
              ],
            ),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'A fresh page for today',
                  message:
                      'Add a habit you want to repeat each day. It will show '
                      'up here, ready to check off.',
                  actionLabel: 'Add your first habit',
                  actionKey: const Key('today-empty-add'),
                  onAction: onAddHabit,
                ),
              )
            else
              ..._buildChecklist(context, habits),
          ],
        );
      },
    );
  }

  List<Widget> _buildChecklist(BuildContext context, List<Habit> habits) {
    final List<Widget> slivers = <Widget>[
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        sliver: SliverList.list(
          children: <Widget>[
            _TodayDateLine(date: controller.today),
            const SizedBox(height: 12),
            _TodayProgressCard(
              completed: controller.completedToday,
              total: controller.totalToday,
              allDone: controller.allDoneToday,
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: controller.allDoneToday
                  ? const Padding(
                      key: ValueKey<String>('all-done'),
                      padding: EdgeInsets.only(top: 12),
                      child: _AllDoneBanner(),
                    )
                  : const SizedBox(
                      key: ValueKey<String>('not-all-done'),
                      width: double.infinity,
                    ),
            ),
          ],
        ),
      ),
    ];

    final Map<DayPart, List<Habit>> grouped = <DayPart, List<Habit>>{};
    for (final Habit habit in habits) {
      grouped.putIfAbsent(habit.dayPart, () => <Habit>[]).add(habit);
    }

    for (final DayPart part in DayPart.values) {
      final List<Habit> partHabits = grouped[part] ?? const <Habit>[];
      if (partHabits.isEmpty) {
        continue;
      }
      final int doneInPart = partHabits
          .where((Habit habit) => controller.isCompleted(habit.id))
          .length;
      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
          sliver: SliverList.list(
            children: <Widget>[
              _SectionHeader(
                part: part,
                completed: doneInPart,
                total: partHabits.length,
              ),
              const SizedBox(height: 10),
              for (int i = 0; i < partHabits.length; i++) ...<Widget>[
                HabitChecklistTile(
                  key: ValueKey<String>('habit-tile-${partHabits[i].id}'),
                  habit: partHabits[i],
                  completed: controller.isCompleted(partHabits[i].id),
                  streak: controller.currentStreak(partHabits[i].id),
                  onTap: () => _toggleHabit(partHabits[i]),
                ),
                if (i != partHabits.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      );
    }

    slivers.add(const SliverToBoxAdapter(child: SizedBox(height: 28)));
    return slivers;
  }
}

class _TodayDateLine extends StatelessWidget {
  const _TodayDateLine({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Row(
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(11),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.calendar_today_rounded,
            size: 17,
            color: scheme.onSecondaryContainer,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            formatLongDate(date),
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({
    required this.completed,
    required this.total,
    required this.allDone,
  });

  final int completed;
  final int total;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double ratio = total == 0 ? 0 : completed / total;
    final int percent = (ratio * 100).round();
    final int remaining = total - completed;
    final String message;
    if (allDone) {
      message = 'Every habit checked. Enjoy the momentum.';
    } else if (completed == 0) {
      message = 'A fresh start. Pick one small win.';
    } else if (remaining == 1) {
      message = 'One habit left. You\u2019ve got this.';
    } else {
      message = '$remaining habits left. Keep the momentum.';
    }

    return Container(
      key: const Key('today-progress-card'),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -52,
            right: -34,
            child: _SoftCircle(
              size: 168,
              color: scheme.onPrimary.withValues(alpha: 0.07),
            ),
          ),
          Positioned(
            bottom: -46,
            left: -30,
            child: _SoftCircle(
              size: 120,
              color: scheme.onPrimary.withValues(alpha: 0.05),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        allDone ? 'DAY COMPLETE' : 'TODAY\u2019S PROGRESS',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onPrimary.withValues(alpha: 0.82),
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '$completed of $total',
                          key: const Key('today-progress-count'),
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: scheme.onPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onPrimary.withValues(alpha: 0.92),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                _ProgressRing(
                  ratio: ratio,
                  percent: percent,
                  completed: completed,
                  total: total,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SoftCircle extends StatelessWidget {
  const _SoftCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.ratio,
    required this.percent,
    required this.completed,
    required this.total,
  });

  final double ratio;
  final int percent;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      label: 'Today\u2019s progress',
      value: '$percent percent, $completed of $total habits complete',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 94,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: ratio.clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double value, Widget? _) {
            return Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox.square(
                  dimension: 94,
                  child: CircularProgressIndicator(
                    value: value,
                    strokeWidth: 9,
                    strokeCap: StrokeCap.round,
                    backgroundColor: scheme.onPrimary.withValues(alpha: 0.22),
                    color: scheme.onPrimary,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(17),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$percent%',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AllDoneBanner extends StatelessWidget {
  const _AllDoneBanner();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      key: const Key('all-done-banner'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.primary.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: scheme.surface,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.celebration_rounded,
              size: 24,
              color: scheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'All done for today',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'A clean sweep. Take a moment to enjoy it.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSecondaryContainer,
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.part,
    required this.completed,
    required this.total,
  });

  final DayPart part;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      header: true,
      child: Row(
        children: <Widget>[
          ExcludeSemantics(
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(11),
              ),
              alignment: Alignment.center,
              child: Icon(part.icon, size: 18, color: scheme.primary),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              part.label,
              style: theme.textTheme.titleLarge?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Semantics(
            label: '$completed of $total complete',
            excludeSemantics: true,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$completed/$total',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
