import 'package:flutter/material.dart';

import '../date_helpers.dart';
import '../habit_actions.dart';
import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime today = DateTime.now();
    final int total = store.habits.length;
    final int done = store.doneCount(today);
    final double progress = store.completion(today);

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('Today'),
          actions: <Widget>[
            IconButton(
              tooltip: 'Add habit',
              onPressed: () => addHabitFromSheet(context, store),
              icon: const Icon(Icons.add),
            ),
            const SizedBox(width: 8),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              Text(
                formatFullDate(today),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _TodaySummary(done: done, total: total, progress: progress),
              const SizedBox(height: 24),
              if (total == 0)
                EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'A clean slate',
                  message: 'Add your first habit and start a daily checklist.',
                  actionLabel: 'Add a habit',
                  onAction: () => addHabitFromSheet(context, store),
                )
              else ...<Widget>[
                Text('Daily checklist', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                for (final Habit habit in store.habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HabitTile(
                      habit: habit,
                      done: store.isDone(habit, today),
                      streak: store.currentStreak(habit),
                      onToggle: () => toggleHabit(store, habit, today),
                    ),
                  ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () => addHabitFromSheet(context, store),
                  icon: const Icon(Icons.add),
                  label: const Text('Add habit'),
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({
    required this.done,
    required this.total,
    required this.progress,
  });

  final int done;
  final int total;
  final double progress;

  String get _headline {
    if (total == 0) {
      return 'No habits yet';
    }
    if (done == total) {
      return 'All done for today';
    }
    if (done == 0) {
      return 'A fresh start';
    }
    return 'Keep going';
  }

  String get _message {
    if (total == 0) {
      return 'Add a habit to begin your daily checklist.';
    }
    return '$done of $total habits complete today.';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Card(
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 88,
              height: 88,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOutCubic,
                    builder: (BuildContext context, double value, Widget? _) {
                      return SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: value,
                          strokeWidth: 8,
                          strokeCap: StrokeCap.round,
                          backgroundColor: scheme.surfaceContainerHighest,
                          color: scheme.primary,
                        ),
                      );
                    },
                  ),
                  Text(
                    '${(progress * 100).round()}%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(_headline, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    _message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: scheme.primary,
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
