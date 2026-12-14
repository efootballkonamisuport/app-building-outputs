import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.onToggle,
    required this.onDelete,
  });

  final Habit habit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Dismissible(
      key: ValueKey<String>(habit.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.only(right: 24),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: ListTile(
          onTap: onToggle,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          leading: CircleAvatar(
            backgroundColor:
                habit.doneToday ? scheme.primaryContainer : scheme.surfaceContainerHighest,
            child: Text(habit.emoji, style: const TextStyle(fontSize: 22)),
          ),
          title: Text(
            habit.name,
            style: theme.textTheme.titleMedium?.copyWith(
              decoration: habit.doneToday ? TextDecoration.lineThrough : null,
              color: habit.doneToday ? scheme.onSurfaceVariant : null,
            ),
          ),
          subtitle: Text(
            habit.streak > 0
                ? '🔥 ${habit.streak} day streak'
                : 'Start your streak today',
          ),
          trailing: Checkbox(
            value: habit.doneToday,
            onChanged: (_) => onToggle(),
          ),
        ),
      ),
    );
  }
}
