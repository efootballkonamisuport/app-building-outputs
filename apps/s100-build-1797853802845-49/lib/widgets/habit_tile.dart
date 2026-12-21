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
    this.onOpen,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final VoidCallback onToggle;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = theme.extension<AppSemantics>();
    final success = semantics?.success ?? scheme.primary;
    final onSuccess = semantics?.onSuccess ?? scheme.onPrimary;
    final successContainer = semantics?.successContainer ?? scheme.primaryContainer;

    final subtitle = completed
        ? 'Done today, $streak day streak'
        : streak > 0
            ? '$streak day streak'
            : 'Ready when you are';

    final check = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: completed ? success : Colors.transparent,
        border: Border.all(
          color: completed ? success : scheme.outline,
          width: 2,
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        child: completed
            ? Icon(
                Icons.check_rounded,
                key: const ValueKey<bool>(true),
                size: 20,
                color: onSuccess,
              )
            : const SizedBox.shrink(key: ValueKey<bool>(false)),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        container: true,
        button: true,
        checked: completed,
        label: '${habit.name}, ${completed ? 'done' : 'not done'}',
        child: Material(
          color: completed
              ? successContainer.withValues(alpha: 0.55)
              : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onOpen ?? onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: completed
                          ? scheme.surfaceContainerHighest
                          : scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          habit.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            decoration:
                                completed ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: onToggle,
                    tooltip: completed ? 'Mark not done' : 'Mark done',
                    icon: check,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
