import 'package:flutter/material.dart';

import '../models.dart';
import '../widgets/add_exercise_dialog.dart';
import '../widgets/reps_picker_sheet.dart';
import '../workout_controller.dart';
import 'history_page.dart';

class WorkoutHomePage extends StatefulWidget {
  const WorkoutHomePage({super.key});

  @override
  State<WorkoutHomePage> createState() => _WorkoutHomePageState();
}

class _WorkoutHomePageState extends State<WorkoutHomePage> {
  static const List<String> _quickExercises = <String>[
    'Bench Press',
    'Squat',
    'Deadlift',
    'Pull-Up',
  ];

  final WorkoutController _controller = WorkoutController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _addExercise() async {
    final String? name = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => const AddExerciseDialog(),
    );
    if (name != null) {
      _controller.addExercise(name);
    }
  }

  Future<int?> _pickReps({
    required String title,
    required String actionLabel,
    required int initialReps,
  }) {
    return showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext context) => RepsPickerSheet(
        title: title,
        actionLabel: actionLabel,
        initialReps: initialReps,
      ),
    );
  }

  Future<void> _addSet(WorkoutExercise exercise) async {
    final int? reps = await _pickReps(
      title: 'Add set to ${exercise.name}',
      actionLabel: 'Add set',
      initialReps: 10,
    );
    if (reps != null) {
      _controller.addSet(exercise, reps);
    }
  }

  Future<void> _editSet(WorkoutExercise exercise, int index) async {
    final int? reps = await _pickReps(
      title: 'Edit set ${index + 1}',
      actionLabel: 'Update set',
      initialReps: exercise.sets[index].reps,
    );
    if (reps != null) {
      _controller.updateSetReps(exercise, index, reps);
    }
  }

  Future<void> _finishWorkout() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Finish workout?'),
        content: Text(
          '${_controller.setCount} sets and ${_controller.totalReps} reps '
          'will be saved to your history.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep training'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Finish'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    _controller.finishWorkout();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Workout saved to history.'),
        action: SnackBarAction(
          label: 'View',
          onPressed: _openHistory,
        ),
      ),
    );
  }

  Future<void> _clearWorkout() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Clear workout?'),
        content: const Text('All exercises and sets will be removed.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      _controller.clearWorkout();
    }
  }

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            WorkoutHistoryPage(controller: _controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Workout Log'),
            actions: <Widget>[
              if (_controller.activeExercises.isNotEmpty)
                IconButton(
                  tooltip: 'Clear workout',
                  onPressed: _clearWorkout,
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
              IconButton(
                tooltip: 'Workout history',
                onPressed: _openHistory,
                icon: const Icon(Icons.history),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _addExercise,
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
          ),
          bottomNavigationBar: _controller.hasLoggedSets
              ? SafeArea(
                  minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: FilledButton.icon(
                    onPressed: _finishWorkout,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    icon: const Icon(Icons.flag_outlined),
                    label: Text(
                      'Finish workout · ${_controller.completedSetCount}/'
                      '${_controller.setCount} sets done',
                    ),
                  ),
                )
              : null,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
            children: <Widget>[
              _SessionSummary(
                exerciseCount: _controller.exerciseCount,
                setCount: _controller.setCount,
                totalReps: _controller.totalReps,
              ),
              const SizedBox(height: 20),
              if (_controller.activeExercises.isEmpty)
                _EmptyState(
                  quickExercises: _quickExercises,
                  onAddExercise: _addExercise,
                  onQuickAdd: (String name) => _controller.addExercise(name),
                )
              else
                ..._controller.activeExercises.map(
                  (WorkoutExercise exercise) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ExerciseCard(
                      exercise: exercise,
                      onAddSet: () => _addSet(exercise),
                      onToggleSet: (int index) =>
                          _controller.toggleSet(exercise, index),
                      onEditSet: (int index) => _editSet(exercise, index),
                      onRemoveSet: (int index) =>
                          _controller.removeSet(exercise, index),
                      onRemoveExercise: () =>
                          _controller.removeExercise(exercise),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SessionSummary extends StatelessWidget {
  const _SessionSummary({
    required this.exerciseCount,
    required this.setCount,
    required this.totalReps,
  });

  final int exerciseCount;
  final int setCount;
  final int totalReps;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final Color foreground = colorScheme.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: <Color>[
            colorScheme.primaryContainer,
            colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.fitness_center, size: 18, color: foreground),
              const SizedBox(width: 8),
              Text(
                'ACTIVE SESSION',
                style: textTheme.labelSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "Today's Workout",
            style: textTheme.headlineSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Log every set, rep, and finish strong.',
            style: textTheme.bodyMedium?.copyWith(
              color: foreground.withValues(alpha: 0.78),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              _SummaryStat(value: '$exerciseCount', label: 'Exercises'),
              _SummaryStat(value: '$setCount', label: 'Sets'),
              _SummaryStat(value: '$totalReps', label: 'Reps'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final Color foreground = colorScheme.onPrimaryContainer;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            style: textTheme.headlineMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: foreground.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.quickExercises,
    required this.onAddExercise,
    required this.onQuickAdd,
  });

  final List<String> quickExercises;
  final VoidCallback onAddExercise;
  final ValueChanged<String> onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        children: <Widget>[
          Container(
            height: 72,
            width: 72,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.sports_gymnastics,
              size: 36,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No exercises yet',
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add an exercise, then log each set and the reps you complete.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onAddExercise,
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
          ),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'QUICK ADD',
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: quickExercises
                  .map(
                    (String name) => ActionChip(
                      avatar: const Icon(Icons.add, size: 18),
                      label: Text(name),
                      onPressed: () => onQuickAdd(name),
                    ),
                  )
                  .toList(),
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
    required this.onAddSet,
    required this.onToggleSet,
    required this.onEditSet,
    required this.onRemoveSet,
    required this.onRemoveExercise,
  });

  final WorkoutExercise exercise;
  final VoidCallback onAddSet;
  final ValueChanged<int> onToggleSet;
  final ValueChanged<int> onEditSet;
  final ValueChanged<int> onRemoveSet;
  final VoidCallback onRemoveExercise;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 22,
                  backgroundColor: colorScheme.primaryContainer,
                  foregroundColor: colorScheme.onPrimaryContainer,
                  child: Text(
                    '${exercise.sets.length}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        exercise.name,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        exercise.sets.isEmpty
                            ? 'No sets logged'
                            : '${exercise.completedSetCount} of '
                                '${exercise.sets.length} sets complete',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove exercise',
                  onPressed: onRemoveExercise,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            if (exercise.sets.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  'Add your first set to start tracking reps.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  children: List<Widget>.generate(
                    exercise.sets.length,
                    (int index) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _SetRow(
                        index: index,
                        set: exercise.sets[index],
                        onToggle: () => onToggleSet(index),
                        onEdit: () => onEditSet(index),
                        onRemove: () => onRemoveSet(index),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: onAddSet,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(46),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Add set'),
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
    required this.onEdit,
    required this.onRemove,
  });

  final int index;
  final WorkoutSet set;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bool done = set.completed;
    final Color background =
        done ? colorScheme.primaryContainer : colorScheme.surface;
    final Color foreground =
        done ? colorScheme.onPrimaryContainer : colorScheme.onSurface;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 48,
                child: Text(
                  'Set ${index + 1}',
                  style: textTheme.labelLarge?.copyWith(color: foreground),
                ),
              ),
              Expanded(
                child: Row(
                  children: <Widget>[
                    Text(
                      '${set.reps}',
                      style: textTheme.titleLarge?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'reps',
                      style: textTheme.bodySmall?.copyWith(
                        color: foreground.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: done ? 'Mark incomplete' : 'Mark complete',
                onPressed: onToggle,
                color:
                    done ? colorScheme.primary : colorScheme.onSurfaceVariant,
                icon: Icon(
                  done ? Icons.check_circle : Icons.radio_button_unchecked,
                ),
              ),
              IconButton(
                tooltip: 'Remove set',
                onPressed: onRemove,
                color: foreground.withValues(alpha: 0.68),
                icon: const Icon(Icons.close, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
