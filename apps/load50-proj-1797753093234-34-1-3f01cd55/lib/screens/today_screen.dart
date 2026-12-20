import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../utils/date_labels.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/daily_progress_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';
import '../widgets/skeleton.dart';

/// The daily checklist: progress at a glance plus one tap per habit.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final today = store.today;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar.large(
            title: const Text('Today'),
            actions: <Widget>[
              IconButton(
                tooltip: 'New habit',
                onPressed: () => showAddHabitSheet(context, store),
                icon: const Icon(Icons.add),
              ),
              const SizedBox(width: 8),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.list(
              children: <Widget>[
                if (store.isLoading)
                  const TodaySkeleton()
                else ...<Widget>[
                  Text(
                    greeting(DateTime.now()),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    longDate(today),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  DailyProgressCard(
                    done: store.doneToday,
                    total: habits.length,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Daily checklist',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${store.doneToday}/${habits.length}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.checklist_rounded,
                      title: 'Start your first habit',
                      message:
                          'Pick one small thing to repeat each day. You can '
                          'add more whenever you are ready.',
                      actionLabel: 'Add a habit',
                      onAction: () => showAddHabitSheet(context, store),
                    )
                  else ...<Widget>[
                    for (var i = 0; i < habits.length; i++) ...<Widget>[
                      HabitTile(
                        habit: habits[i],
                        today: today,
                        onToggle: () {
                          HapticFeedback.selectionClick();
                          store.toggle(habits[i]);
                        },
                      ),
                      if (i != habits.length - 1) const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => showAddHabitSheet(context, store),
                      icon: const Icon(Icons.add),
                      label: const Text('Add habit'),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
