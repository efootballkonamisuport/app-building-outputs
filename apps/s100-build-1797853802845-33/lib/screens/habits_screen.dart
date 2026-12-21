import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_card.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  void _deleteHabit(BuildContext context, Habit habit) {
    final int index = store.habits.indexOf(habit);
    final Habit? removed = store.removeHabit(habit.id);
    if (removed == null) return;
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(removed, index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, Widget? child) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = store.habits;

        return Scaffold(
          appBar: AppBar(
            title: const Text('My habits'),
            actions: <Widget>[
              IconButton(
                tooltip: 'New habit',
                onPressed: () => showAddHabitSheet(context, store),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: <Widget>[
              Text(
                habits.isEmpty
                    ? 'Build a routine you can keep.'
                    : '${habits.length} habits in your daily routine.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              if (habits.isEmpty)
                EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'No habits yet',
                  message:
                      'Start with something tiny, like one glass of water.',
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
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            habit.isDoneToday
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            size: 22,
                            color: habit.isDoneToday
                                ? scheme.primary
                                : scheme.outline,
                          ),
                          IconButton(
                            tooltip: 'Delete ${habit.name}',
                            onPressed: () => _deleteHabit(context, habit),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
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
            ],
          ),
        );
      },
    );
  }
}
