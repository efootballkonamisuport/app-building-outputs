import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

enum HabitMenuAction { edit, delete }

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.completed,
    required this.streak,
    this.onTap,
    this.onToggle,
    this.onEdit,
    this.onDelete,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final VoidCallback? onTap;
  final VoidCallback? onToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  bool get _showsMenu => onEdit != null || onDelete != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = habitAccentColor(habit.toneIndex, scheme);
    final container = habitContainerColor(habit.toneIndex, scheme);
    final success = successColor(scheme);

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: container,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(habit.icon, color: accent, size: 26),
                  ),
                  if (completed)
                    Positioned(
                      right: -3,
                      bottom: -3,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: success,
                          shape: BoxShape.circle,
                          border: Border.all(color: scheme.surface, width: 2),
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: scheme.surface,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _Meta(
                          icon: Icons.schedule_rounded,
                          label: '${habit.minutes} min',
                        ),
                        _Meta(
                          icon: Icons.local_fire_department_rounded,
                          label: streak == 0
                              ? 'New habit'
                              : '$streak day streak',
                        ),
                        if (completed)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: successContainerColor(scheme),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Done today',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: success,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              if (_showsMenu)
                PopupMenuButton<HabitMenuAction>(
                  tooltip: 'Habit options',
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                  onSelected: (action) {
                    switch (action) {
                      case HabitMenuAction.edit:
                        onEdit?.call();
                        break;
                      case HabitMenuAction.delete:
                        onDelete?.call();
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: HabitMenuAction.edit,
                      child: ListTile(
                        leading: Icon(Icons.edit_rounded),
                        title: Text('Edit habit'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: HabitMenuAction.delete,
                      child: ListTile(
                        leading: Icon(
                          Icons.delete_outline_rounded,
                          color: scheme.error,
                        ),
                        title: Text(
                          'Delete habit',
                          style: TextStyle(color: scheme.error),
                        ),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                )
              else
                Checkbox(
                  value: completed,
                  onChanged: onToggle == null ? null : (_) => onToggle!.call(),
                  shape: const CircleBorder(),
                  side: BorderSide(color: scheme.outline, width: 1.6),
                  fillColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return success;
                    }
                    return Colors.transparent;
                  }),
                  checkColor: scheme.surface,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
