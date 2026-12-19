import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import 'habit_visuals.dart';

class HabitChecklistTile extends StatelessWidget {
  const HabitChecklistTile({
    super.key,
    required this.habit,
    required this.store,
    required this.date,
  });

  final Habit habit;
  final HabitStore store;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool done = store.isDone(habit.id, date);
    final int streak = store.currentStreak(habit.id);
    final Color foreground = habitForeground(context, habit.color);
    final Color container = habitContainer(context, habit.color);
    final String subtitle = done
        ? 'Done today'
        : streak > 0
            ? '$streak day streak'
            : 'Start a streak today';

    void toggle() {
      HapticFeedback.selectionClick();
      store.toggleDone(habit.id, date);
    }

    return Card(
      color: done ? scheme.surfaceContainerHigh : scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: toggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: container,
                  shape: BoxShape.circle,
                ),
                child: Icon(habit.icon, color: foreground, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: done
                            ? scheme.onSurfaceVariant
                            : scheme.onSurface,
                        decoration:
                            done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Checkbox(
                value: done,
                onChanged: (_) => toggle(),
                semanticLabel: done
                    ? 'Mark ${habit.name} as not done'
                    : 'Mark ${habit.name} as done',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
