import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../state/workout_store.dart';
import '../utils/formatters.dart';
import '../widgets/entry_dialogs.dart';

class WorkoutDetailScreen extends StatelessWidget {
  const WorkoutDetailScreen({
    super.key,
    required this.store,
    required this.session,
  });

  final WorkoutStore store;
  final WorkoutSession session;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(session.name),
        actions: <Widget>[
          IconButton(
            tooltip: 'Delete workout',
            onPressed: () => _confirmDelete(context),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addExercise(context),
        icon: const Icon(Icons.add),
        label: const Text('Add exercise'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: <Widget>[
              _HeaderStats(session: session),
              const SizedBox(height: 16),
              if (session.exercises.isEmpty)
                _EmptyExercises(onAdd: () => _addExercise(context))
              else
                for (final exercise in session.exercises)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ExerciseCard(
                      exercise: exercise,
                      onToggle: store.toggleSet,
                      onAddSet: () => _addSet(context, exercise),
                      onRemoveSet: (set) => store.removeSet(exercise, set),
                      onRemoveExercise: () =>
                          store.removeExercise(session, exercise),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addExercise(BuildContext context) async {
    final draft = await showExerciseDialog(context);
    if (draft == null) return;
    store.addExercise(session, draft.name, draft.reps, draft.weight);
  }

  Future<void> _addSet(BuildContext context, Exercise exercise) async {
    final last = exercise.sets.isEmpty ? null : exercise.sets.last;
    final draft = await showSetDialog(
      context,
      exerciseName: exercise.name,
      initialReps: last?.reps ?? 8,
      initialWeight: last?.weight ?? 0,
    );
    if (draft == null) return;
    store.addSet(exercise, draft.reps, draft.weight);
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete workout?'),
          content: Text(
            '"${session.name}" and all of its sets will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    store.removeSession(session);
    if (!context.mounted) return;
    Navigator.of(context).pop();
  }
}

class _HeaderStats extends StatelessWidget {
  const _HeaderStats({required this.session});

  final WorkoutSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            formatDate(session.date),
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onPrimaryContainer.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${session.exercises.length} exercises',
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              _HeaderStat(
                value: '${session.totalSets}',
                label: 'Sets',
              ),
              _HeaderStat(
                value: '${session.totalReps}',
                label: 'Reps',
              ),
              _HeaderStat(
                value: '${session.completedSets}',
                label: 'Done',
              ),
              _HeaderStat(
                value: formatVolume(session.volume),
                label: 'Vol (kg)',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.onToggle,
    required this.onAddSet,
    required this.onRemoveSet,
    required this.onRemoveExercise,
  });

  final Exercise exercise;
  final ValueChanged<WorkoutSet> onToggle;
  final VoidCallback onAddSet;
  final ValueChanged<WorkoutSet> onRemoveSet;
  final VoidCallback onRemoveExercise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          exercise.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${exercise.completedSets}/${exercise.sets.length} '
                          'sets · ${exercise.totalReps} reps',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Exercise options',
                  onSelected: (value) {
                    if (value == 'add') onAddSet();
                    if (value == 'remove') onRemoveExercise();
                  },
                  itemBuilder: (_) => const <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'add',
                      child: Text('Add set'),
                    ),
                    PopupMenuItem<String>(
                      value: 'remove',
                      child: Text('Remove exercise'),
                    ),
                  ],
                ),
              ],
            ),
            if (exercise.sets.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No sets yet — add one below.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              for (var i = 0; i < exercise.sets.length; i++)
                _SetRow(
                  index: i,
                  set: exercise.sets[i],
                  onToggle: () => onToggle(exercise.sets[i]),
                  onRemove: () => onRemoveSet(exercise.sets[i]),
                ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onAddSet,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add set'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.index,
    required this.set,
    required this.onToggle,
    required this.onRemove,
  });

  final int index;
  final WorkoutSet set;
  final VoidCallback onToggle;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: <Widget>[
        Checkbox(
          value: set.completed,
          shape: const CircleBorder(),
          onChanged: (_) => onToggle(),
        ),
        Expanded(
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                'Set ${index + 1} · ${set.reps} reps · '
                '${formatWeight(set.weight)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: set.completed ? scheme.onSurfaceVariant : null,
                  decoration: set.completed ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Remove set',
          onPressed: onRemove,
          icon: Icon(
            Icons.close,
            size: 20,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _EmptyExercises extends StatelessWidget {
  const _EmptyExercises({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: <Widget>[
          Icon(Icons.format_list_numbered, size: 40, color: scheme.primary),
          const SizedBox(height: 12),
          Text('No exercises yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Add your first exercise to start logging sets and reps.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
          ),
        ],
      ),
    );
  }
}
