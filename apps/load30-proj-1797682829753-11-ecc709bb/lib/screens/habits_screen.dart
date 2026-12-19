import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  void _deleteHabit(BuildContext context, Habit habit) {
    final int index = store.habits.indexOf(habit);
    store.removeHabit(habit.id);
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.insertHabit(index, habit),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = store.habits;

        return Scaffold(
          appBar: AppBar(title: const Text('Habits')),
          body: habits.isEmpty
              ? _EmptyHabits(
                  onAdd: () => showAddHabitSheet(context, store),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: <Widget>[
                    Text(
                      'Your routine',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Remove a habit any time and undo right away if needed.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _HabitManageTile(
                          habit: habit,
                          streak: habit.streak(store.today),
                          onDelete: () => _deleteHabit(context, habit),
                        ),
                      ),
                    const SizedBox(height: 4),
                    FilledButton.icon(
                      onPressed: () => showAddHabitSheet(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add habit'),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _HabitManageTile extends StatelessWidget {
  const _HabitManageTile({
    required this.habit,
    required this.streak,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = Color(habit.colorValue);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: Text(habit.emoji, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    habit.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${habit.totalCheckIns} check-ins · $streak day streak',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Delete ${habit.name}',
              onPressed: onDelete,
              icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHabits extends StatelessWidget {
  const _EmptyHabits({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.grid_view_rounded,
                  size: 44,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Nothing here yet',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Add a habit and it will appear on your daily checklist.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add habit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
