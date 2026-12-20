import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'habit_form_sheet.dart';
import 'habit_tracker_controller.dart';
import 'models.dart';
import 'shared_widgets.dart';

enum _HabitMenuAction { edit, delete }

class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key, required this.controller});

  final HabitTrackerController controller;

  Future<void> _openHabitSheet(BuildContext context, {Habit? habit}) async {
    final bool? saved = await showHabitFormSheet(
      context,
      controller: controller,
      habit: habit,
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              habit == null
                  ? 'Habit added to your checklist.'
                  : 'Habit updated.',
            ),
          ),
        );
    }
  }

  Future<void> _deleteHabit(BuildContext context, Habit habit) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Delete "${habit.name}"?',
      message: 'Its check-ins and streak will be removed too.',
      confirmLabel: 'Delete',
      cancelLabel: 'Keep habit',
      destructive: true,
    );
    if (!confirmed) return;
    controller.deleteHabit(habit.id);
    HapticFeedback.mediumImpact();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${habit.name} was deleted.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) {
        final List<Habit> habits = controller.habits;
        final ColorScheme scheme = Theme.of(context).colorScheme;
        final TextTheme textTheme = Theme.of(context).textTheme;

        return CustomScrollView(
          key: const PageStorageKey<String>('habits-scroll'),
          primary: false,
          slivers: <Widget>[
            SliverAppBar.large(
              title: const Text('Habits'),
              actions: <Widget>[
                if (habits.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: FilledButton.icon(
                      onPressed: () => _openHabitSheet(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.checklist_rounded,
                      title: 'Build your daily checklist',
                      message:
                          'Add a habit you want to repeat. Keep it small enough to feel easy on busy days.',
                      action: FilledButton.icon(
                        onPressed: () => _openHabitSheet(context),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Create a habit'),
                      ),
                    )
                  else ...<Widget>[
                    Text(
                      'Shape the checklist that fits your day. Tap a habit to edit it, or open the menu to delete it.',
                      style: textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final Habit habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _HabitManageCard(
                          habit: habit,
                          streak: controller.currentStreak(habit.id),
                          weekDone: controller.weekCompletedFor(habit.id),
                          doneToday: controller.isCompletedToday(habit.id),
                          onEdit: () => _openHabitSheet(context, habit: habit),
                          onDelete: () => _deleteHabit(context, habit),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Center(
                      child: Text(
                        '${habits.length} habit${habits.length == 1 ? '' : 's'} on your checklist',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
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
    required this.habit,
    required this.streak,
    required this.weekDone,
    required this.doneToday,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final int weekDone;
  final bool doneToday;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: '${habit.name}. ${habit.cue}. $streak-day streak. '
          '$weekDone of 7 days this week.',
      hint: 'Double tap to edit this habit.',
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    HabitIconBadge(
                        icon: habit.icon, tone: habit.tone, size: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(habit.name, style: textTheme.titleMedium),
                          if (habit.cue.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 2),
                            Text(
                              habit.cue,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    PopupMenuButton<_HabitMenuAction>(
                      tooltip: 'More options for ${habit.name}',
                      icon: const Icon(Icons.more_vert_rounded),
                      onSelected: (_HabitMenuAction action) {
                        switch (action) {
                          case _HabitMenuAction.edit:
                            onEdit();
                            break;
                          case _HabitMenuAction.delete:
                            onDelete();
                            break;
                        }
                      },
                      itemBuilder: (BuildContext context) {
                        return <PopupMenuEntry<_HabitMenuAction>>[
                          const PopupMenuItem<_HabitMenuAction>(
                            value: _HabitMenuAction.edit,
                            child: Row(
                              children: <Widget>[
                                Icon(Icons.edit_outlined, size: 20),
                                SizedBox(width: 12),
                                Expanded(child: Text('Edit habit')),
                              ],
                            ),
                          ),
                          PopupMenuItem<_HabitMenuAction>(
                            value: _HabitMenuAction.delete,
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  Icons.delete_outline_rounded,
                                  size: 20,
                                  color: scheme.error,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Delete habit',
                                    style: TextStyle(color: scheme.error),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ];
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      InfoPill(
                        icon: Icons.local_fire_department_rounded,
                        label: '$streak-day streak',
                      ),
                      InfoPill(
                        icon: Icons.calendar_today_rounded,
                        label: '$weekDone of 7 this week',
                      ),
                      InfoPill(
                        icon: doneToday
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        label: doneToday ? 'Done today' : 'Open today',
                        highlighted: doneToday,
                      ),
                    ],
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
