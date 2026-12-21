import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../utils/formatting.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_card.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, Widget? child) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = store.habits;
        final today = DateTime.now();

        return Scaffold(
          body: CustomScrollView(
            slivers: <Widget>[
              SliverAppBar.large(
                title: const Text('Today'),
                backgroundColor: scheme.surface,
                surfaceTintColor: Colors.transparent,
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    Text(
                      longDate(today),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ProgressCard(
                      progress: store.todayProgress,
                      done: store.doneToday,
                      total: store.totalHabits,
                      allDone: store.allDoneToday,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Daily checklist',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        if (habits.isNotEmpty)
                          Text(
                            '${store.doneToday}/${store.totalHabits}',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.primary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (habits.isEmpty)
                      EmptyState(
                        icon: Icons.playlist_add_check_circle_outlined,
                        title: 'A fresh start',
                        message:
                            'Add your first habit and begin with one small daily win.',
                        actionLabel: 'Create a habit',
                        onAction: () => showAddHabitSheet(context, store),
                      )
                    else ...<Widget>[
                      for (final habit in habits)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: HabitCard(
                            habit: habit,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              store.toggleToday(habit.id);
                            },
                          ),
                        ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => showAddHabitSheet(context, store),
                          icon: const Icon(Icons.add),
                          label: const Text('New habit'),
                        ),
                      ),
                    ],
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.progress,
    required this.done,
    required this.total,
    required this.allDone,
  });

  final double progress;
  final int done;
  final int total;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final headline = allDone
        ? 'All done for today'
        : done == 0
            ? 'Ready when you are'
            : 'Nice momentum';
    final detail = allDone
        ? 'Every habit is checked off. Rest easy.'
        : total == 0
            ? 'Add a habit to start your checklist.'
            : '$done of $total habits checked in';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 76,
            height: 76,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  strokeCap: StrokeCap.round,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
                Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(
                        '${(progress * 100).round()}%',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(headline, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: theme.textTheme.bodyMedium?.copyWith(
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
