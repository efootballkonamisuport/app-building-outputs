import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_composer.dart';
import '../habit_store.dart';
import '../shared.dart';

class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key, required this.store});

  final HabitStore store;

  void _deleteHabit(BuildContext context, Habit habit) {
    final removed = store.removeHabit(habit.id);
    if (removed == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${habit.name} deleted.'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            store.restoreHabit(removed);
            HapticFeedback.selectionClick();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final habits = store.habits;

    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(title: Text('My habits')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: [
              Text(
                'Small actions, repeated daily.',
                style: textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              if (habits.isEmpty)
                EmptyState(
                  icon: Icons.spa_outlined,
                  title: 'No habits yet',
                  message:
                      'Choose one small action you would like to repeat each day.',
                  actionLabel: 'Create a habit',
                  onAction: () => addHabitFlow(context, store),
                )
              else ...[
                for (final habit in habits) ...[
                  _HabitRow(
                    habit: habit,
                    today: store.today,
                    onEdit: () => editHabitFlow(context, store, habit),
                    onDelete: () => _deleteHabit(context, habit),
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => addHabitFlow(context, store),
                    icon: const Icon(Icons.add),
                    label: const Text('New habit'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

enum _HabitAction { edit, delete }

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    required this.habit,
    required this.today,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final streak = habit.currentStreak(today);

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EmojiBadge(emoji: habit.emoji, color: habit.color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${habit.completionCount} check-ins',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    streakLabel(streak),
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<_HabitAction>(
              tooltip: 'Habit options',
              onSelected: (action) {
                switch (action) {
                  case _HabitAction.edit:
                    onEdit();
                    break;
                  case _HabitAction.delete:
                    onDelete();
                    break;
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: _HabitAction.edit,
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 12),
                      Flexible(child: Text('Edit habit')),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: _HabitAction.delete,
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline),
                      SizedBox(width: 12),
                      Flexible(child: Text('Delete habit')),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
