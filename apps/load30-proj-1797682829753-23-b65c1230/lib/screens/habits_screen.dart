import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_scope.dart';
import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/app_empty_state.dart';
import '../widgets/habit_visuals.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.onAddHabit});

  final VoidCallback onAddHabit;

  Future<void> _confirmDelete(
    BuildContext context,
    HabitStore store,
    Habit habit,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        final ColorScheme scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            'This removes "${habit.name}" and its check-in history.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      store.deleteHabit(habit.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('Deleted "${habit.name}".')),
          );
      }
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> active = store.activeHabits;
    final List<Habit> archived = store.archivedHabits;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('Habits')),
          if (store.isLoading)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverToBoxAdapter(child: _HabitsSkeleton()),
            )
          else if (active.isEmpty && archived.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: AppEmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'Build your checklist',
                  message:
                      'Add a habit you want to do every day. You can archive or remove it at any time.',
                  actionLabel: 'Add habit',
                  onAction: onAddHabit,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.list(
                children: <Widget>[
                  Text(
                    '${active.length} active ${active.length == 1 ? 'habit' : 'habits'}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add),
                      label: const Text('Add habit'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (active.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        'No active habits right now. Restore one below or add a new habit.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    for (final Habit habit in active) ...<Widget>[
                      _HabitManageTile(
                        habit: habit,
                        store: store,
                        onArchive: () {
                          HapticFeedback.selectionClick();
                          store.archiveHabit(habit.id, archived: true);
                          _showMessage(context, 'Archived "${habit.name}".');
                        },
                        onRestore: () {
                          HapticFeedback.selectionClick();
                          store.archiveHabit(habit.id, archived: false);
                          _showMessage(context, 'Restored "${habit.name}".');
                        },
                        onDelete: () => _confirmDelete(context, store, habit),
                      ),
                      const SizedBox(height: 8),
                    ],
                  if (archived.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 16),
                    Text(
                      'Archived',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final Habit habit in archived) ...<Widget>[
                      _HabitManageTile(
                        habit: habit,
                        store: store,
                        onArchive: () {
                          HapticFeedback.selectionClick();
                          store.archiveHabit(habit.id, archived: true);
                        },
                        onRestore: () {
                          HapticFeedback.selectionClick();
                          store.archiveHabit(habit.id, archived: false);
                          _showMessage(context, 'Restored "${habit.name}".');
                        },
                        onDelete: () => _confirmDelete(context, store, habit),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

enum _ManageAction { archive, restore, delete }

class _HabitManageTile extends StatelessWidget {
  const _HabitManageTile({
    required this.habit,
    required this.store,
    required this.onArchive,
    required this.onRestore,
    required this.onDelete,
  });

  final Habit habit;
  final HabitStore store;
  final VoidCallback onArchive;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String subtitle = habit.archived
        ? 'Archived'
        : 'Current streak: ${store.currentStreak(habit.id)} ${store.currentStreak(habit.id) == 1 ? 'day' : 'days'}';

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: habitContainer(context, habit.color),
            shape: BoxShape.circle,
          ),
          child: Icon(
            habit.icon,
            size: 24,
            color: habitForeground(context, habit.color),
          ),
        ),
        title: Text(
          habit.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: habit.archived ? scheme.onSurfaceVariant : scheme.onSurface,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        trailing: PopupMenuButton<_ManageAction>(
          tooltip: 'Options for ${habit.name}',
          onSelected: (_ManageAction action) {
            switch (action) {
              case _ManageAction.archive:
                onArchive();
                break;
              case _ManageAction.restore:
                onRestore();
                break;
              case _ManageAction.delete:
                onDelete();
                break;
            }
          },
          itemBuilder: (BuildContext context) {
            return <PopupMenuEntry<_ManageAction>>[
              if (habit.archived)
                const PopupMenuItem<_ManageAction>(
                  value: _ManageAction.restore,
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.unarchive_outlined),
                      SizedBox(width: 12),
                      Text('Restore'),
                    ],
                  ),
                )
              else
                const PopupMenuItem<_ManageAction>(
                  value: _ManageAction.archive,
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.archive_outlined),
                      SizedBox(width: 12),
                      Text('Archive'),
                    ],
                  ),
                ),
              PopupMenuItem<_ManageAction>(
                value: _ManageAction.delete,
                child: Row(
                  children: <Widget>[
                    Icon(Icons.delete_outline, color: scheme.error),
                    const SizedBox(width: 12),
                    Text('Delete', style: TextStyle(color: scheme.error)),
                  ],
                ),
              ),
            ];
          },
        ),
      ),
    );
  }
}

class _HabitsSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final Color placeholder = Theme.of(context).colorScheme.surfaceContainerHigh;

    Widget block({required double height, double radius = 20}) {
      return Container(
        height: height,
        decoration: BoxDecoration(
          color: placeholder,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
    }

    return Semantics(
      label: 'Loading habits',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          block(height: 22, radius: 10),
          const SizedBox(height: 12),
          block(height: 48, radius: 16),
          const SizedBox(height: 16),
          for (int i = 0; i < 4; i++) ...<Widget>[
            block(height: 78),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
