import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';
import 'check_button.dart';

/// A single habit in the daily checklist.
class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.today,
    required this.onToggle,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = habit.isDoneOn(today);
    final streak = habit.currentStreak(today);

    final String detail;
    if (done) {
      detail = streak > 1 ? 'Done today, $streak day streak' : 'Done today';
    } else if (streak > 0) {
      detail = '$streak day streak, check in to keep it';
    } else {
      detail = 'Tap to check in';
    }

    final radius = BorderRadius.circular(18);

    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}. $detail',
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: done ? scheme.successContainer : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: done
                ? scheme.success.withValues(alpha: 0.45)
                : scheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(
              children: <Widget>[
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: done
                        ? scheme.success.withValues(alpha: 0.18)
                        : scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    habit.icon,
                    size: 24,
                    color: done
                        ? scheme.onSuccessContainer
                        : scheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          decoration: done ? TextDecoration.lineThrough : null,
                          decorationColor: scheme.onSurfaceVariant,
                          color:
                              done ? scheme.onSurfaceVariant : scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        detail,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                CheckButton(done: done),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
