import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../theme.dart';
import 'habit_editor_page.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  void _openEditor(BuildContext context, {Habit? habit}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HabitEditorPage(store: store, habit: habit),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            '${habit.title} and its check-in history will be removed from this session.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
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
    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      store.deleteHabit(habit.id);
    }
  }

  Future<void> _confirmClearToday(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Reset today?'),
          content: const Text(
            "This clears all of today's check marks. Your past days stay intact.",
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      store.clearToday();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final DateTime now = DateTime.now();
        final List<Habit> habits = store.habits;

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Habits')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  Text(
                    'Daily routines',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap a habit to edit it. Keep the list short and kind to yourself.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (habits.isEmpty)
                    _EmptyHabits(onAdd: () => _openEditor(context))
                  else ...<Widget>[
                    for (final Habit habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _HabitRow(
                          habit: habit,
                          now: now,
                          onEdit: () => _openEditor(context, habit: habit),
                          onDelete: () => _confirmDelete(context, habit),
                        ),
                      ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => _openEditor(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                    if (store.anyDoneToday) ...<Widget>[
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () => _confirmClearToday(context),
                        icon: const Icon(Icons.restart_alt_rounded),
                        label: const Text("Reset today's check-ins"),
                      ),
                    ],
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
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final DateTime now;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppPalette palette = theme.extension<AppPalette>()!;
    final Color accent =
        palette.habitAccents[habit.accent % palette.habitAccents.length];
    final int streak = habit.streak(now);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onEdit,
        contentPadding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
        leading: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(14),
          ),
          child: ExcludeSemantics(
            child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
          ),
        ),
        title: Text(
          habit.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '$streak day streak · ${habit.totalCompletions} check-ins',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        trailing: PopupMenuButton<_HabitAction>(
          tooltip: 'Habit options',
          icon: const Icon(Icons.more_vert_rounded),
          onSelected: (_HabitAction action) {
            switch (action) {
              case _HabitAction.edit:
                onEdit();
                break;
              case _HabitAction.delete:
                onDelete();
                break;
            }
          },
          itemBuilder: (BuildContext context) =>
              const <PopupMenuEntry<_HabitAction>>[
            PopupMenuItem<_HabitAction>(
              value: _HabitAction.edit,
              child: Row(
                children: <Widget>[
                  Icon(Icons.edit_outlined),
                  SizedBox(width: 12),
                  Text('Edit'),
                ],
              ),
            ),
            PopupMenuItem<_HabitAction>(
              value: _HabitAction.delete,
              child: Row(
                children: <Widget>[
                  Icon(Icons.delete_outline_rounded),
                  SizedBox(width: 12),
                  Text('Delete'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHabits extends StatelessWidget {
  const _EmptyHabits({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: <Widget>[
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.self_improvement_rounded,
                size: 32,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No habits yet',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start with one small thing you can repeat daily.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Create a habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
