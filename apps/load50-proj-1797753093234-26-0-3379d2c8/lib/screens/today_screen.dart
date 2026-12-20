import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../widgets/bottom_cta.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.tracker,
    required this.onOpenHabits,
  });

  final HabitTracker tracker;
  final VoidCallback onOpenHabits;

  void _handleToggle(BuildContext context, Habit habit) {
    final today = tracker.today;
    final wasDone = tracker.isCompleted(habit.id, today);
    final nowDone = tracker.toggleHabit(habit.id, today);
    final scheduled = tracker.habitsFor(today);
    final allDone = scheduled.isNotEmpty &&
        tracker.completedCountOn(today) == scheduled.length;

    if (!wasDone && nowDone && allDone) {
      HapticFeedback.mediumImpact();
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('All habits done for today. Lovely work.'),
        ),
      );
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = tracker.today;
    final scheduled = tracker.habitsFor(today);
    final completed = tracker.completedCountOn(today);
    final hasHabits = !tracker.isEmpty;

    return Column(
      children: <Widget>[
        Expanded(
          child: CustomScrollView(
            primary: false,
            slivers: <Widget>[
              SliverAppBar.large(
                pinned: true,
                title: const Text('Load 26-0'),
              ),
              if (!hasHabits)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: EmptyState(
                      icon: Icons.checklist_rounded,
                      title: 'Start with one small habit',
                      message:
                          'Your daily checklist lives here. Add a habit you can repeat, then tick it off each day.',
                      actionLabel: 'Create your first habit',
                      onAction: () => showHabitEditor(context, tracker),
                    ),
                  ),
                )
              else if (scheduled.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: EmptyState(
                      icon: Icons.wb_sunny_rounded,
                      title: 'A lighter day',
                      message:
                          'Nothing is scheduled for today. Enjoy the pause, or add something new to your routine.',
                      actionLabel: 'See all habits',
                      actionIcon: Icons.list_alt_rounded,
                      primaryAction: false,
                      onAction: onOpenHabits,
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate(<Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 16,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                formatFullDate(today),
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _ProgressHero(
                        scheduled: scheduled.length,
                        completed: completed,
                      ),
                      const SizedBox(height: 24),
                      for (final part in DayPart.values)
                        if (scheduled
                            .any((habit) => habit.dayPart == part)) ...<Widget>[
                          _DayPartHeader(
                            part: part,
                            total: scheduled
                                .where((habit) => habit.dayPart == part)
                                .length,
                            done: scheduled
                                .where((habit) =>
                                    habit.dayPart == part &&
                                    tracker.isCompleted(habit.id, today))
                                .length,
                          ),
                          const SizedBox(height: 8),
                          for (final habit in scheduled.where(
                            (habit) => habit.dayPart == part,
                          )) ...<Widget>[
                            HabitTile(
                              habit: habit,
                              completed: tracker.isCompleted(habit.id, today),
                              streak: tracker.currentStreak(habit),
                              onToggle: () => _handleToggle(context, habit),
                            ),
                            const SizedBox(height: 8),
                          ],
                          const SizedBox(height: 16),
                        ],
                    ]),
                  ),
                ),
            ],
          ),
        ),
        if (hasHabits)
          BottomCta(
            label: 'New habit',
            icon: Icons.add_rounded,
            onPressed: () => showHabitEditor(context, tracker),
          ),
      ],
    );
  }
}

class _ProgressHero extends StatelessWidget {
  const _ProgressHero({required this.scheduled, required this.completed});

  final int scheduled;
  final int completed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final rate = scheduled == 0 ? 0.0 : completed / scheduled;
    final percent = (rate * 100).round();
    final allDone = scheduled > 0 && completed == scheduled;

    final String support;
    if (allDone) {
      support = 'All done for today. Lovely work.';
    } else if (completed == 0) {
      support = 'Pick one small win to get started.';
    } else if (rate >= 0.5) {
      support = 'You are over halfway there. Keep going.';
    } else {
      support = 'Nice start. One at a time.';
    }

    return Container(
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      "TODAY'S PROGRESS",
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$completed of $scheduled complete',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      support,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Semantics(
                label: '$percent percent complete',
                child: ExcludeSemantics(
                  child: SizedBox(
                    width: 82,
                    height: 82,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        SizedBox.expand(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: rate),
                            duration: const Duration(milliseconds: 550),
                            curve: Curves.easeOutCubic,
                            builder: (BuildContext context, double value,
                                Widget? child) {
                              return CircularProgressIndicator(
                                value: value,
                                strokeWidth: 8,
                                strokeCap: StrokeCap.round,
                                backgroundColor: scheme.onPrimaryContainer
                                    .withValues(alpha: 0.16),
                                color: scheme.onPrimaryContainer,
                              );
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '$percent%',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (allDone) ...<Widget>[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: semantic.successContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.celebration_rounded,
                    size: 20,
                    color: semantic.onSuccessContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Daily checklist complete',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: semantic.onSuccessContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DayPartHeader extends StatelessWidget {
  const _DayPartHeader({
    required this.part,
    required this.total,
    required this.done,
  });

  final DayPart part;
  final int total;
  final int done;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              part.icon,
              size: 18,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              part.label,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
          ),
          Text(
            '$done of $total',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
