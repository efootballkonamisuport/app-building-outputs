import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';
import 'habit_check.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({super.key, required this.habit, required this.onToggle});

  final Habit habit;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppPalette palette = theme.extension<AppPalette>()!;
    final Color accent =
        palette.habitAccents[habit.accent % palette.habitAccents.length];
    final DateTime now = DateTime.now();
    final bool done = habit.isDone(now);
    final int streak = habit.streak(now);
    final String statusText = done
        ? 'Done today'
        : streak > 0
            ? '$streak day streak'
            : 'Start your streak';
    final IconData statusIcon =
        done ? Icons.check_circle_rounded : Icons.local_fire_department_rounded;
    final Color statusColor = done ? palette.success : scheme.onSurfaceVariant;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ExcludeSemantics(
                  child: Text(
                    habit.emoji,
                    style: const TextStyle(fontSize: 26),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: scheme.onSurfaceVariant,
                        color:
                            done ? scheme.onSurfaceVariant : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(statusIcon, size: 16, color: statusColor),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            statusText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              HabitCheck(
                done: done,
                accent: accent,
                onTap: onToggle,
                semanticLabel: done
                    ? '${habit.title}, completed today'
                    : '${habit.title}, not completed today',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
