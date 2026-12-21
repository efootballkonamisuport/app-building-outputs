import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_form_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/skeleton.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _openAddSheet(BuildContext context) =>
      showHabitFormSheet(context, store);

  Future<void> _openEditSheet(BuildContext context, Habit habit) =>
      showHabitFormSheet(context, store, habit: habit);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Today')),
          body: store.isLoading
              ? const ChecklistSkeleton()
              : _TodayBody(
                  store: store,
                  onAdd: () => _openAddSheet(context),
                  onEdit: (habit) => _openEditSheet(context, habit),
                ),
        );
      },
    );
  }
}

class _TodayBody extends StatelessWidget {
  const _TodayBody({
    required this.store,
    required this.onAdd,
    required this.onEdit,
  });

  final HabitStore store;
  final VoidCallback onAdd;
  final ValueChanged<Habit> onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final now = DateTime.now();
    final dateLabel = MaterialLocalizations.of(context).formatFullDate(now);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: <Widget>[
        Text(
          dateLabel,
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        _ProgressCard(
          progress: store.todayProgress,
          done: store.doneToday,
          total: store.totalHabits,
        ),
        const SizedBox(height: 24),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Daily checklist',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (habits.isNotEmpty)
              Text(
                '${store.doneToday} of ${habits.length}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (habits.isEmpty)
          EmptyState(
            icon: Icons.checklist_rounded,
            title: 'Start small',
            message: 'Add one habit you can finish today. Small steps add up.',
            actionLabel: 'Add a habit',
            onAction: onAdd,
          )
        else ...<Widget>[
          for (final habit in habits) ...<Widget>[
            HabitTile(
              habit: habit,
              onToggle: () {
                HapticFeedback.lightImpact();
                store.toggleToday(habit);
              },
              onEdit: () => onEdit(habit),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add habit'),
          ),
        ],
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.progress,
    required this.done,
    required this.total,
  });

  final double progress;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (progress * 100).round();
    final complete = total > 0 && done == total;
    final status = total == 0
        ? 'Add a habit to begin'
        : complete
        ? 'All done. Nice work.'
        : '$done of $total habits done';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      "Today's progress",
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$percent%',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  complete
                      ? Icons.check_rounded
                      : Icons.local_fire_department_rounded,
                  color: scheme.onPrimary,
                  size: 30,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: scheme.onPrimaryContainer.withValues(
                alpha: 0.12,
              ),
              color: scheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            status,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
