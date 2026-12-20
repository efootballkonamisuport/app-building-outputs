import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.completed,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = HabitTint.of(context, habit.accent.seed);
    final streakLabel = streak > 0
        ? (streak == 1 ? '1 day streak' : '$streak day streak')
        : 'Start a streak';

    return Semantics(
      container: true,
      button: true,
      checked: completed,
      excludeSemantics: true,
      label: '${habit.name}, ${completed ? 'done' : 'not done'}, $streakLabel',
      hint: completed
          ? 'Double tap to mark as not done'
          : 'Double tap to mark as done',
      onTap: onToggle,
      child: Material(
        color: completed ? scheme.surfaceContainer : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: <Widget>[
                ExcludeSemantics(
                  child: Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tint.container,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      habit.emoji,
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(fontSize: 22, height: 1),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: completed
                              ? scheme.onSurfaceVariant
                              : scheme.onSurface,
                          fontWeight: FontWeight.w600,
                          decoration:
                              completed ? TextDecoration.lineThrough : null,
                          decorationColor: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            streak > 0
                                ? Icons.local_fire_department_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 15,
                            color: streak > 0
                                ? scheme.tertiary
                                : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              streakLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: streak > 0
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: completed ? scheme.primary : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: completed ? scheme.primary : scheme.outline,
                      width: 2,
                    ),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    transitionBuilder: (child, animation) => ScaleTransition(
                      scale: animation,
                      child: child,
                    ),
                    child: completed
                        ? Icon(
                            Icons.check_rounded,
                            key: const ValueKey<String>('done'),
                            size: 20,
                            color: scheme.onPrimary,
                          )
                        : const SizedBox.shrink(key: ValueKey<String>('todo')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
