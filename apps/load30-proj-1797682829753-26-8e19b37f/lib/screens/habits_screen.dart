import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: const Text('My habits')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            Text(
              'Shape the checklist that fits your day.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            if (habits.isEmpty)
              EmptyState(
                emoji: '📝',
                title: 'No habits yet',
                message:
                    'Create a habit and it will appear on your daily checklist.',
                actionLabel: 'Add a habit',
                actionIcon: Icons.add,
                onAction: () => showHabitSheet(context, store: store),
              )
            else ...<Widget>[
              for (final habit in habits)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _HabitCard(
                    habit: habit,
                    streak: habit.streakOn(now),
                    onEdit: () => showHabitSheet(
                      context,
                      store: store,
                      habit: habit,
                    ),
                    onDelete: () => _confirmDelete(context, habit),
                  ),
                ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => showHabitSheet(context, store: store),
                icon: const Icon(Icons.add),
                label: const Text('Add a habit'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final scheme = Theme.of(context).colorScheme;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Remove habit?'),
          content: Text(
            '"${habit.name}" and its check-in history will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      store.removeHabit(habit.id);
    }
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.streak,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = Color(habit.colorValue);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        child: Row(
          children: <Widget>[
            CircleAvatar(
              radius: 22,
              backgroundColor: accent.withValues(alpha: 0.16),
              child: Text(habit.emoji, style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    habit.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    streak > 0
                        ? '$streak-day streak'
                        : 'No streak yet',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Habit options',
              onSelected: (String value) {
                if (value == 'edit') {
                  onEdit();
                } else {
                  onDelete();
                }
              },
              itemBuilder: (BuildContext context) => const <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'edit',
                  child: Text('Edit'),
                ),
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Text('Remove'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
