import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/date_helpers.dart';
import 'common.dart';

class TodayHabitCard extends StatelessWidget {
  const TodayHabitCard({
    super.key,
    required this.habit,
    required this.done,
    required this.streak,
    required this.onToggle,
    required this.onEdit,
  });

  final Habit habit;
  final bool done;
  final int streak;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cardColor = done
        ? Color.alphaBlend(
            scheme.primaryContainer.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.30 : 0.36,
            ),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: done
              ? scheme.primary.withValues(alpha: 0.28)
              : scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
            child: Row(
              children: <Widget>[
                HabitIconBadge(habit: habit, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          MetaLabel(
                            icon: habit.timeSlot.icon,
                            label: habit.timeSlot.label,
                          ),
                          MetaLabel(
                            icon: Icons.local_fire_department_rounded,
                            label: formatStreakDays(streak),
                            iconColor: scheme.tertiary,
                          ),
                          if (done)
                            Text(
                              'تم اليوم',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                _CheckButton(done: done, habitName: habit.name, onTap: onToggle),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckButton extends StatelessWidget {
  const _CheckButton({
    required this.done,
    required this.habitName,
    required this.onTap,
  });

  final bool done;
  final String habitName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = done ? 'إلغاء إنجاز $habitName' : 'تسجيل إنجاز $habitName';
    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: done ? 'إلغاء الإنجاز' : 'تسجيل الإنجاز',
        excludeFromSemantics: true,
        child: InkResponse(
          onTap: onTap,
          radius: 28,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? scheme.primary : Colors.transparent,
                  border: Border.all(
                    color: done ? scheme.primary : scheme.outline,
                    width: 2.2,
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: done
                      ? Icon(
                          Icons.check_rounded,
                          key: const ValueKey<bool>(true),
                          size: 21,
                          color: scheme.onPrimary,
                        )
                      : const SizedBox.shrink(key: ValueKey<bool>(false)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _ManageAction { edit, delete }

class ManageHabitCard extends StatelessWidget {
  const ManageHabitCard({
    super.key,
    required this.habit,
    required this.streak,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
            child: Row(
              children: <Widget>[
                HabitIconBadge(habit: habit, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          MetaLabel(
                            icon: Icons.event_repeat_rounded,
                            label: habit.scheduleDescription,
                          ),
                          MetaLabel(
                            icon: Icons.local_fire_department_rounded,
                            label: formatStreakDays(streak),
                            iconColor: scheme.tertiary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<_ManageAction>(
                  tooltip: 'خيارات العادة',
                  icon: Icon(Icons.more_horiz_rounded, color: scheme.onSurfaceVariant),
                  color: scheme.surfaceContainerHigh,
                  surfaceTintColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  onSelected: (action) {
                    if (action == _ManageAction.edit) {
                      onEdit();
                    } else {
                      onDelete();
                    }
                  },
                  itemBuilder: (context) => <PopupMenuEntry<_ManageAction>>[
                    PopupMenuItem<_ManageAction>(
                      value: _ManageAction.edit,
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.edit_rounded, size: 20, color: scheme.onSurfaceVariant),
                          const SizedBox(width: 12),
                          Text('تعديل العادة', style: theme.textTheme.bodyLarge),
                        ],
                      ),
                    ),
                    PopupMenuItem<_ManageAction>(
                      value: _ManageAction.delete,
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.delete_outline_rounded, size: 20, color: scheme.error),
                          const SizedBox(width: 12),
                          Text(
                            'حذف العادة',
                            style: theme.textTheme.bodyLarge?.copyWith(color: scheme.error),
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
      ),
    );
  }
}
