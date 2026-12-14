import 'package:flutter/material.dart';

import '../dialogs.dart';
import '../models.dart';
import '../store.dart';

class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({
    super.key,
    required this.store,
    required this.exerciseId,
  });

  final WorkoutStore store;
  final String exerciseId;

  Future<void> _addSet(BuildContext context) async {
    final result = await showSetDialog(context);
    if (result != null) {
      store.addSet(exerciseId, weight: result.weight, reps: result.reps);
    }
  }

  Future<void> _editSet(BuildContext context, WorkoutSet workoutSet) async {
    final result = await showSetDialog(
      context,
      title: 'Edit set',
      weight: workoutSet.weight,
      reps: workoutSet.reps,
    );
    if (result == null) {
      return;
    }
    final exercise = store.exerciseById(exerciseId);
    if (exercise == null) {
      return;
    }
    final index = exercise.sets.indexOf(workoutSet);
    if (index == -1) {
      return;
    }
    store.updateSet(
      exerciseId,
      index,
      weight: result.weight,
      reps: result.reps,
    );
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final exercise = store.exerciseById(exerciseId);
        if (exercise == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('This exercise was removed.')),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(exercise.name),
            actions: [
              IconButton(
                tooltip: 'Rename',
                onPressed: () => _rename(context, exercise),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addSet(context),
            icon: const Icon(Icons.add),
            label: const Text('Set'),
          ),
          body: exercise.sets.isEmpty
              ? _EmptySets(onAdd: () => _addSet(context))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: exercise.sets.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _DetailSummary(exercise: exercise),
                      );
                    }
                    final setIndex = index - 1;
                    final workoutSet = exercise.sets[setIndex];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        margin: EdgeInsets.zero,
                        child: ListTile(
                          leading: Checkbox(
                            value: workoutSet.completed,
                            onChanged: (_) =>
                                store.toggleSet(exerciseId, setIndex),
                          ),
                          title: Text('Set ${setIndex + 1}'),
                          subtitle: Text(
                            '${formatWeight(workoutSet.weight)} kg × '
                            '${workoutSet.reps} reps  ·  '
                            '${formatWeight(workoutSet.volume)} kg',
                          ),
                          trailing: PopupMenuButton<String>(
                            tooltip: 'Set options',
                            onSelected: (value) {
                              if (value == 'edit') {
                                _editSet(context, workoutSet);
                              } else if (value == 'delete') {
                                store.removeSet(exerciseId, setIndex);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem<String>(
                                value: 'edit',
                                child: Text('Edit'),
                              ),
                              PopupMenuItem<String>(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

class _DetailSummary extends StatelessWidget {
  const _DetailSummary({required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 28,
          runSpacing: 12,
          children: [
            _labelValue(context, 'Sets', '${exercise.totalSets}'),
            _labelValue(context, 'Reps', '${exercise.totalReps}'),
            _labelValue(
              context,
              'Volume',
              '${formatWeight(exercise.totalVolume)} kg',
            ),
          ],
        ),
      ),
    );
  }

  Widget _labelValue(BuildContext context, String label, String value) {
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

class _EmptySets extends StatelessWidget {
  const _EmptySets({required this.onAdd});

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
            Icon(
              Icons.format_list_numbered,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('No sets logged', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Add a set with its weight and reps.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add set'),
            ),
          ],
        ),
      ),
    );
  }
}
