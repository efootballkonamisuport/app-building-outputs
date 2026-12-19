import 'package:flutter/material.dart';

import '../habit_scope.dart';
import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/app_empty_state.dart';
import '../widgets/habit_checklist_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.onAddHabit});

  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime today = dateOnly(DateTime.now());
    final List<Habit> habits = store.activeHabits;
    final int done = store.completedOn(today);

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('Today')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList.list(
              children: <Widget>[
                Text(
                  formatFullDate(today),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                if (store.isLoading)
                  const _TodaySkeleton()
                else if (habits.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 32),
                    child: AppEmptyState(
                      icon: Icons.checklist_rounded,
                      title: 'Your checklist is empty',
                      message:
                          'Add your first habit and it will show up here every day.',
                      actionLabel: 'Add habit',
                      onAction: onAddHabit,
                    ),
                  )
                else ...<Widget>[
                  _ProgressCard(done: done, total: habits.length),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add),
                      label: const Text('Add habit'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Daily checklist',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$done/${habits.length}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (final Habit habit in habits) ...<Widget>[
                    HabitChecklistTile(
                      habit: habit,
                      store: store,
                      date: today,
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (done == habits.length)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.celebration_outlined,
                            color: scheme.primary,
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'All habits complete for today. Enjoy the win.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double ratio = total == 0 ? 0 : done / total;
    final int percent = (ratio * 100).round();
    final String message;
    if (done == 0) {
      message = 'Check off your first habit to get the day rolling.';
    } else if (done >= total) {
      message = 'Every habit checked. Enjoy the win.';
    } else {
      message = 'Nice pace. A few more to finish strong.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 84,
              height: 84,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: ratio,
                      strokeWidth: 9,
                      strokeCap: StrokeCap.round,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                  Text(
                    '$percent%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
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
                  Text(
                    'Daily progress',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$done of $total done',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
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

class _TodaySkeleton extends StatelessWidget {
  const _TodaySkeleton();

  @override
  Widget build(BuildContext context) {
    final Color placeholder =
        Theme.of(context).colorScheme.surfaceContainerHigh;

    Widget block({double? width, required double height, double radius = 20}) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: placeholder,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
    }

    return Semantics(
      label: 'Loading today checklist',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          block(height: 128),
          const SizedBox(height: 16),
          block(width: double.infinity, height: 48, radius: 16),
          const SizedBox(height: 24),
          block(width: 160, height: 20, radius: 10),
          const SizedBox(height: 12),
          for (int i = 0; i < 3; i++) ...<Widget>[
            block(height: 78),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
