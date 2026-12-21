import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitChecklistCard extends StatelessWidget {
  const HabitChecklistCard({
    super.key,
    required this.habit,
    required this.done,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.habitPalette;
    final accent = habit.tone.colorFor(theme.brightness);
    final cardColor = done
        ? Color.alphaBlend(
            palette.successContainer.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.62 : 0.58,
            ),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;
    final titleColor = done ? palette.onSuccessContainer : scheme.onSurface;
    final supportingColor = done
        ? palette.onSuccessContainer.withValues(alpha: 0.86)
        : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      toggled: done,
      label: '${habit.name}, ${done ? 'done today' : 'not done today'}',
      child: Material(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(habit.icon, color: accent, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: titleColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        done ? 'Checked off for today' : 'Tap to check off',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: supportingColor,
                        ),
                      ),
                      if (streak > 0) ...<Widget>[
                        const SizedBox(height: 6),
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: 16,
                              color: done ? palette.onSuccessContainer : accent,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                '$streak day streak',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: supportingColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? palette.success : Colors.transparent,
                    border: done
                        ? null
                        : Border.all(color: scheme.outline, width: 2),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (
                      Widget child,
                      Animation<double> animation,
                    ) {
                      return ScaleTransition(scale: animation, child: child);
                    },
                    child: done
                        ? Icon(
                            Icons.check_rounded,
                            key: const ValueKey<String>('done'),
                            color: palette.onSuccess,
                            size: 26,
                          )
                        : const SizedBox(
                            key: ValueKey<String>('empty'),
                            width: 24,
                            height: 24,
                          ),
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
