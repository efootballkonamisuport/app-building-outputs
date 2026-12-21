import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({super.key, required this.habit, required this.store});

  final Habit habit;
  final HabitStore store;

  void _toggle() {
    HapticFeedback.selectionClick();
    store.toggleHabit(habit.id);
  }

  void _handleMenuAction(BuildContext context, String action) {
    if (action != 'delete') return;
    final messenger = ScaffoldMessenger.of(context);
    final removed = store.removeHabit(habit.id);
    if (removed == null) return;
    HapticFeedback.mediumImpact();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${habit.name}" removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              HapticFeedback.selectionClick();
              store.restoreHabit(removed);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final done = store.isDoneToday(habit);
    final streak = store.currentStreak(habit);
    final streakLabel = streak == 0
        ? 'Start a streak today'
        : '$streak day${streak == 1 ? '' : 's'} streak';

    return Card(
      color: done ? scheme.surfaceContainerHigh : scheme.surfaceContainerLow,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: _toggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: done
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Text(
                        habit.emoji,
                        style: const TextStyle(fontSize: 22),
                        textScaler: TextScaler.noScaling,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: done ? FontWeight.w700 : FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_fire_department_rounded,
                          size: 16,
                          color: streak > 0
                              ? scheme.tertiary
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            streakLabel,
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Checkbox(
                value: done,
                onChanged: (_) => _toggle(),
                semanticLabel: done
                    ? 'Mark ${habit.name} as not done'
                    : 'Mark ${habit.name} as done',
              ),
              PopupMenuButton<String>(
                tooltip: 'More options for ${habit.name}',
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                onSelected: (value) => _handleMenuAction(context, value),
                itemBuilder: (context) => [
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded, color: scheme.error),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            'Delete habit',
                            style: TextStyle(color: scheme.error),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
