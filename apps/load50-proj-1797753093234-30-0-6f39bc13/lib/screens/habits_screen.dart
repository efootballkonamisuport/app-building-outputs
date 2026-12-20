import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_glyph.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.controller,
    required this.onAddHabit,
    required this.onEditHabit,
  });

  final HabitTrackerController controller;
  final VoidCallback onAddHabit;
  final ValueChanged<Habit> onEditHabit;

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.delete_outline_rounded, size: 28),
          title: Text('Delete "${habit.name}"?'),
          content: const Text(
            'This removes its check-ins and streak. You can\u2019t undo it.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep habit'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () {
                HapticFeedback.mediumImpact();
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      controller.deleteHabit(habit.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final List<Habit> habits = controller.habits;
        return CustomScrollView(
          key: const PageStorageKey<String>('habits-scroll'),
          slivers: <Widget>[
            SliverAppBar.large(
              title: const Text('Habits'),
              actions: <Widget>[
                if (habits.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: FilledButton.icon(
                      key: const Key('habits-add-habit'),
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add habit'),
                    ),
                  ),
              ],
            ),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.playlist_add_check_rounded,
                  title: 'Start with one small habit',
                  message:
                      'Think of something you can repeat every day. You can '
                      'always add more once it feels natural.',
                  actionLabel: 'Add a habit',
                  actionKey: const Key('habits-empty-add'),
                  onAction: onAddHabit,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                sliver: SliverList.list(
                  children: <Widget>[
                    Text(
                      '${habits.length} daily '
                      '${habits.length == 1 ? 'habit' : 'habits'} '
                      '\u00b7 Tap one to edit',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 12),
                    for (int i = 0; i < habits.length; i++) ...<Widget>[
                      _HabitManageCard(
                        key: ValueKey<String>('habit-card-${habits[i].id}'),
                        habit: habits[i],
                        doneToday: controller.isCompleted(habits[i].id),
                        summary: controller.weekSummaryFor(habits[i].id),
                        onEdit: () => onEditHabit(habits[i]),
                        onDelete: () => _confirmDelete(context, habits[i]),
                      ),
                      if (i != habits.length - 1) const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    super.key,
    required this.habit,
    required this.doneToday,
    required this.summary,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final bool doneToday;
  final HabitWeekSummary summary;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String semanticLabel = '${habit.name}, ${habit.dayPart.label}, '
        '${summary.completed} of ${summary.due} check-ins in the last 7 days, '
        '${doneToday ? 'completed today' : 'not completed today'}';

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: Row(
          children: <Widget>[
            Expanded(
              child: Semantics(
                button: true,
                label: semanticLabel,
                hint: 'Opens habit editor',
                onTap: onEdit,
                excludeSemantics: true,
                child: InkWell(
                  onTap: onEdit,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
                    child: Row(
                      children: <Widget>[
                        HabitGlyph(
                          habit: habit,
                          size: 48,
                          showStatusBadge: true,
                          completedToday: doneToday,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                habit.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Icon(
                                      habit.dayPart.icon,
                                      size: 15,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      '${habit.dayPart.label} \u00b7 '
                                      '${summary.completed}/${summary.due} '
                                      'this week',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: summary.ratio.clamp(0.0, 1.0),
                                  minHeight: 6,
                                  color: scheme.primary,
                                  backgroundColor:
                                      scheme.surfaceContainerHighest,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: IconButton(
                key: ValueKey<String>('habit-delete-${habit.id}'),
                tooltip: 'Delete ${habit.name}',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
