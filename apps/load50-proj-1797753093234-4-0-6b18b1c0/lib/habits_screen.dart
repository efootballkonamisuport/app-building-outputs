import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'add_habit_sheet.dart';
import 'habit.dart';
import 'theme.dart';
import 'widgets.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            'This removes "${habit.name}" and its check-in history.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text('Delete', style: TextStyle(color: scheme.error)),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    final index = store.indexOf(habit);
    store.removeHabit(habit);
    HapticFeedback.mediumImpact();

    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted ${habit.name}'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.restoreHabit(habit, index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final habits = store.habits;

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              title: const Text('Habits'),
              actions: [
                IconButton(
                  onPressed: () => showAddHabitSheet(context, store),
                  tooltip: 'Add habit',
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.fact_check_rounded,
                      title: 'No habits yet',
                      message:
                          'Add a habit you want to repeat and it will show up here.',
                      actionLabel: 'Add habit',
                      onAction: () => showAddHabitSheet(context, store),
                    )
                  else ...[
                    Text(
                      '${habits.length} habits',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Everything you are tracking.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _HabitRow(
                          habit: habit,
                          now: now,
                          onDelete: () => _confirmDelete(context, habit),
                        ),
                      ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => showAddHabitSheet(context, store),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add habit'),
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    required this.habit,
    required this.now,
    required this.onDelete,
  });

  final Habit habit;
  final DateTime now;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final streak = habit.currentStreak(now);
    final accent = habitAccentColor(habit.accentIndex, scheme.brightness);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          HabitSymbol(
            emoji: habit.emoji,
            accentIndex: habit.accentIndex,
            size: 44,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  habit.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      streak > 0
                          ? Icons.local_fire_department_rounded
                          : Icons.timelapse_rounded,
                      size: 16,
                      color: streak > 0 ? accent : scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        streak > 0 ? '$streak day streak' : 'No streak yet',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '·',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '${habit.totalCheckIns} check-ins',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
          IconButton(
            onPressed: onDelete,
            tooltip: 'Delete ${habit.name}',
            icon: const Icon(Icons.delete_outline_rounded),
            color: scheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
