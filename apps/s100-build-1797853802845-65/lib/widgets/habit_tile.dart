import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.onToggle,
    required this.onEdit,
  });

  final Habit habit;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = habit.isDoneOn(DateTime.now());
    final streak = habit.currentStreak();

    final Color foreground = done
        ? scheme.onSecondaryContainer
        : scheme.onSurface;
    final Color secondaryForeground = done
        ? scheme.onSecondaryContainer
        : scheme.onSurfaceVariant;

    return Material(
      color: done ? scheme.secondaryContainer : scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: done
                      ? scheme.secondary
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: foreground,
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.local_fire_department_rounded,
                          size: 16,
                          color: streak > 0
                              ? scheme.tertiary
                              : secondaryForeground,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            streak == 0 ? 'Start today' : '$streak day streak',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: secondaryForeground,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Semantics(
                label: done
                    ? '${habit.name}, completed'
                    : '${habit.name}, not completed',
                child: Checkbox(
                  value: done,
                  onChanged: (_) => onToggle(),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  side: BorderSide(color: scheme.outline, width: 2),
                ),
              ),
              IconButton(
                tooltip: 'Edit ${habit.name}',
                onPressed: onEdit,
                icon: const Icon(Icons.more_vert),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
