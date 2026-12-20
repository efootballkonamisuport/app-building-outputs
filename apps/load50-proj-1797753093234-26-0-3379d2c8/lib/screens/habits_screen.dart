import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../widgets/bottom_cta.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.tracker});

  final HabitTracker tracker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = tracker.habits;

    return Column(
      children: <Widget>[
        Expanded(
          child: CustomScrollView(
            primary: false,
            slivers: <Widget>[
              SliverAppBar.large(
                pinned: true,
                title: const Text('Habits'),
              ),
              if (habits.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: EmptyState(
                      icon: Icons.checklist_rounded,
                      title: 'No habits yet',
                      message:
                          'Add a small habit you can repeat each day. You can change the name, icon, or schedule at any time.',
                      actionLabel: 'Create a habit',
                      onAction: () => showHabitEditor(context, tracker),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate(<Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
                        child: Text(
                          habits.length == 1
                              ? '1 habit in your routine'
                              : '${habits.length} habits in your routine',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      for (final habit in habits)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _HabitCard(habit: habit, tracker: tracker),
                        ),
                    ]),
                  ),
                ),
            ],
          ),
        ),
        if (habits.isNotEmpty)
          BottomCta(
            label: 'New habit',
            icon: Icons.add_rounded,
            onPressed: () => showHabitEditor(context, tracker),
          ),
      ],
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({required this.habit, required this.tracker});

  final Habit habit;
  final HabitTracker tracker;

  Future<void> _confirmDelete(BuildContext context) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: const Text('Delete this habit?'),
          content: Text(
            'Remove "${habit.name}" and its check-in history from your routine?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final removed = tracker.removeHabit(habit.id);
    if (removed == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${removed.habit.name} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => tracker.restoreHabit(removed.habit, removed.index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = HabitTint.of(context, habit.accent.seed);
    final today = tracker.today;
    final summary = tracker.totalsForHabit(habit, addDays(today, -6), today);
    final streak = tracker.currentStreak(habit);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 4, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ExcludeSemantics(
                  child: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tint.container,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      habit.emoji,
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(fontSize: 24, height: 1),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          habit.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            _MetaItem(
                              icon: Icons.event_repeat_rounded,
                              label: describeSchedule(habit.weekdays),
                            ),
                            _MetaItem(
                              icon: habit.dayPart.icon,
                              label: habit.dayPart.label,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                PopupMenuButton<_HabitAction>(
                  tooltip: 'Habit options',
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                  onSelected: (_HabitAction action) {
                    if (action == _HabitAction.edit) {
                      showHabitEditor(context, tracker, habit: habit);
                    } else {
                      _confirmDelete(context);
                    }
                  },
                  itemBuilder: (BuildContext context) {
                    return <PopupMenuEntry<_HabitAction>>[
                      PopupMenuItem<_HabitAction>(
                        value: _HabitAction.edit,
                        child: Row(
                          children: <Widget>[
                            const Icon(Icons.edit_outlined, size: 20),
                            const SizedBox(width: 12),
                            Text('Edit habit',
                                style: theme.textTheme.bodyMedium),
                          ],
                        ),
                      ),
                      PopupMenuItem<_HabitAction>(
                        value: _HabitAction.delete,
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: scheme.error,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Delete habit',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.error,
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
              padding: const EdgeInsets.only(right: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        streak > 0
                            ? Icons.local_fire_department_rounded
                            : Icons.local_fire_department_outlined,
                        size: 16,
                        color: streak > 0
                            ? scheme.tertiary
                            : scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          streak > 0
                              ? '$streak day streak'
                              : 'No active streak',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          summary.scheduled == 0
                              ? 'No check-ins this week yet'
                              : '${summary.completed} of ${summary.scheduled} this week',
                          textAlign: TextAlign.end,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: summary.rate,
                      minHeight: 8,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: tint.accent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 15, color: scheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
