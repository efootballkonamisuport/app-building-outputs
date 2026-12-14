import 'package:flutter/material.dart';

import '../dialogs.dart';
import '../models.dart';
import '../store.dart';
import 'exercise_detail_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final WorkoutStore store;

  Future<void> _addExercise(BuildContext context) async {
    final name = await showNameDialog(context);
    if (name != null) {
      store.addExercise(name);
    }
  }

  Future<void> _addSet(BuildContext context, Exercise exercise) async {
    final result = await showSetDialog(context);
    if (result != null) {
      store.addSet(exercise.id, weight: result.weight, reps: result.reps);
    }
  }

  Future<void> _rename(BuildContext context, Exercise exercise) async {
    final name = await showNameDialog(
      context,
      title: 'Rename exercise',
      initial: exercise.name,
    );
    if (name != null) {
      store.renameExercise(exercise.id, name);
    }
  }

  void _remove(BuildContext context, Exercise exercise) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete exercise?'),
        content: Text(
          'Remove ${exercise.name} and all of its sets from this workout.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              store.removeExercise(exercise.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _finish(BuildContext context) {
    if (store.isEmpty) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    store.finishWorkout();
    messenger.showSnackBar(
      const SnackBar(content: Text('Workout saved to history.')),
    );
  }

  void _discard(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard workout?'),
        content: const Text(
          'This clears the current workout without saving it to history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              store.discardWorkout();
            },
            child: const Text('Discard'),
          ),
        ],
      ),
    );
  }

  void _openExercise(BuildContext context, Exercise exercise) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExerciseDetailScreen(
          store: store,
          exerciseId: exercise.id,
        ),
      ),
    );
  }

  void _openHistory(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => HistoryScreen(store: store)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final exercises = store.exercises;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Workout Log'),
            actions: [
              IconButton(
                tooltip: 'History',
                onPressed: () => _openHistory(context),
                icon: const Icon(Icons.history),
              ),
              PopupMenuButton<String>(
                tooltip: 'Workout options',
                onSelected: (value) {
                  if (value == 'finish') {
                    _finish(context);
                  } else if (value == 'discard') {
                    _discard(context);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem<String>(
                    value: 'finish',
                    child: Text('Finish workout'),
                  ),
                  PopupMenuItem<String>(
                    value: 'discard',
                    child: Text('Discard workout'),
                  ),
                ],
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addExercise(context),
            icon: const Icon(Icons.add),
            label: const Text('Exercise'),
          ),
          body: exercises.isEmpty
              ? _EmptyWorkout(onAdd: () => _addExercise(context))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    _SummaryCard(
                      store: store,
                      onFinish: () => _finish(context),
                      onDiscard: () => _discard(context),
                    ),
                    const SizedBox(height: 16),
                    for (final exercise in exercises) ...[
                      _ExerciseCard(
                        exercise: exercise,
                        onOpen: () => _openExercise(context, exercise),
                        onAddSet: () => _addSet(context, exercise),
                        onToggleSet: (index) =>
                            store.toggleSet(exercise.id, index),
                        onRename: () => _rename(context, exercise),
                        onDelete: () => _remove(context, exercise),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.store,
    required this.onFinish,
    required this.onDiscard,
  });

  final WorkoutStore store;
  final VoidCallback onFinish;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Current workout',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 28,
              runSpacing: 12,
              children: [
                _Stat(label: 'Exercises', value: '${store.exercises.length}'),
                _Stat(label: 'Sets', value: '${store.totalSets}'),
                _Stat(label: 'Reps', value: '${store.totalReps}'),
                _Stat(label: 'Done', value: '${store.completedSets}'),
                _Stat(
                  label: 'Volume',
                  value: '${formatWeight(store.totalVolume)} kg',
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onFinish,
                    icon: const Icon(Icons.check),
                    label: const Text('Finish'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onDiscard,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Discard'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.onOpen,
    required this.onAddSet,
    required this.onToggleSet,
    required this.onRename,
    required this.onDelete,
  });

  final Exercise exercise;
  final VoidCallback onOpen;
  final VoidCallback onAddSet;
  final ValueChanged<int> onToggleSet;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.name,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${exercise.totalSets} sets · '
                          '${exercise.totalReps} reps · '
                          '${exercise.completedSets} done',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Exercise options',
                    onSelected: (value) {
                      if (value == 'rename') {
                        onRename();
                      } else if (value == 'delete') {
                        onDelete();
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem<String>(
                        value: 'rename',
                        child: Text('Rename'),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                  ),
                ],
              ),
              if (exercise.sets.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No sets yet — add your first set.',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(top: 8, right: 8),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var index = 0;
                          index < exercise.sets.length;
                          index++)
                        _SetChip(
                          workoutSet: exercise.sets[index],
                          onTap: () => onToggleSet(index),
                        ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: TextButton.icon(
                  onPressed: onAddSet,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add set'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SetChip extends StatelessWidget {
  const _SetChip({required this.workoutSet, required this.onTap});

  final WorkoutSet workoutSet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InputChip(
      selected: workoutSet.completed,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      avatar: workoutSet.completed
          ? Icon(Icons.check, size: 16, color: scheme.onSecondaryContainer)
          : null,
      label: Text('${formatWeight(workoutSet.weight)} × ${workoutSet.reps}'),
      labelStyle: TextStyle(
        color: workoutSet.completed
            ? scheme.onSecondaryContainer
            : scheme.onSurfaceVariant,
      ),
      selectedColor: scheme.secondaryContainer,
      side: BorderSide(
        color:
            workoutSet.completed ? Colors.transparent : scheme.outlineVariant,
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _EmptyWorkout extends StatelessWidget {
  const _EmptyWorkout({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.fitness_center, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text('No exercises yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Add an exercise to start logging sets and reps.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add exercise'),
            ),
          ],
        ),
      ),
    );
  }
}
