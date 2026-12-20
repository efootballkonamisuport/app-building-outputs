import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_labels.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';
import '../widgets/week_strip.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _openAddHabit(BuildContext context) async {
    final result = await showModalBottomSheet<AddHabitResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const AddHabitSheet(),
    );
    if (result == null) return;
    store.addHabit(
      name: result.name,
      emoji: result.emoji,
      color: result.color,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Added "${result.name}"')),
      );
  }

  void _deleteHabit(BuildContext context, Habit habit) {
    final index = store.removeHabit(habit.id);
    if (index < 0) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${habit.name}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(habit, index),
          ),
        ),
      );
  }

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this habit?'),
        content: Text(
          '"${habit.name}" will be removed from your daily checklist.',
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
      ),
    );
    if (confirmed == true && context.mounted) {
      _deleteHabit(context, habit);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 78,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Text('Today'),
            Text(
              longDate(store.today),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final habits = store.habits;
          final days = store.lastSevenDays;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: <Widget>[
              _TodayHero(store: store),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                  child: WeekStrip(days: days, today: store.today),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Daily checklist',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  if (habits.isNotEmpty) ...<Widget>[
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: () => _openAddHabit(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add'),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              if (habits.isEmpty)
                _EmptyChecklist(onAdd: () => _openAddHabit(context))
              else
                for (final habit in habits) ...<Widget>[
                  HabitTile(
                    habit: habit,
                    completed: store.isCompletedToday(habit),
                    streak: habit.currentStreak(),
                    onToggle: () => store.toggleToday(habit.id),
                    onDelete: () => _deleteHabit(context, habit),
                    onLongPress: () => _confirmDelete(context, habit),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _TodayHero extends StatelessWidget {
  const _TodayHero({required this.store});

  final HabitStore store;

  String get _message {
    if (store.totalHabits == 0) return 'A fresh start';
    if (store.todayFraction == 0) return 'Ready when you are';
    if (store.todayFraction < 0.5) return 'Nice beginning';
    if (store.todayFraction < 1) return 'Almost there';
    return 'All done today';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final onContainer = scheme.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: <Widget>[
          ProgressRing(
            value: store.todayFraction,
            size: 84,
            strokeWidth: 9,
            color: scheme.primary,
            trackColor: onContainer.withValues(alpha: 0.16),
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  '${store.completedToday}/${store.totalHabits}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: onContainer,
                  ),
                ),
                Text(
                  'done',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: onContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _message,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: onContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${store.completedToday} of ${store.totalHabits} habits checked off for ${monthDay(store.today)}.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: onContainer,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: store.todayFraction,
                    minHeight: 8,
                    color: scheme.primary,
                    backgroundColor: onContainer.withValues(alpha: 0.16),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChecklist extends StatelessWidget {
  const _EmptyChecklist({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: <Widget>[
            Icon(
              Icons.playlist_add_check_rounded,
              size: 48,
              color: scheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Your checklist is clear',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Add a habit you want to practice every day.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add your first habit'),
            ),
          ],
        ),
      ),
    );
  }
}
