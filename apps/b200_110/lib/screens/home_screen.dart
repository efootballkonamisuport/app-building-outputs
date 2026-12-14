import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../state/workout_store.dart';
import '../utils/formatters.dart';
import 'add_workout_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final WorkoutStore store;

  Future<void> _openAddWorkout(BuildContext context) async {
    final bool? added = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) => AddWorkoutScreen(store: store),
      ),
    );
    if (added == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Workout logged')),
      );
    }
  }

  Future<void> _confirmClear(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Clear workout log?'),
          content: const Text('This removes every logged workout and set.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Clear all'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) store.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Workout Log'),
            actions: <Widget>[
              PopupMenuButton<String>(
                tooltip: 'Log options',
                onSelected: (String value) {
                  if (value == 'clear') _confirmClear(context);
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'clear',
                    enabled: store.entries.isNotEmpty,
                    child: const Text('Clear all'),
                  ),
                ],
              ),
            ],
          ),
          body: ListView(
            key: const Key('workout-log-list'),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: <Widget>[
              _SummaryCard(store: store),
              const SizedBox(height: 20),
              if (store.entries.isEmpty)
                const _EmptyState()
              else ...<Widget>[
                Text(
                  'Recent workouts',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final WorkoutEntry entry in store.entries) ...<Widget>[
                  _EntryCard(store: store, entry: entry),
                  const SizedBox(height: 12),
                ],
              ],
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddWorkout(context),
            icon: const Icon(Icons.add),
            label: const Text('Log workout'),
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.store});

  final WorkoutStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    return Card(
      elevation: 0,
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
        child: Row(
          children: <Widget>[
            _Stat(value: '${store.totalWorkouts}', label: 'Workouts'),
            _Divider(color: colors.onPrimaryContainer),
            _Stat(value: '${store.totalSets}', label: 'Sets'),
            _Divider(color: colors.onPrimaryContainer),
            _Stat(value: '${store.totalReps}', label: 'Reps'),
            _Divider(color: colors.onPrimaryContainer),
            _Stat(value: formatVolume(store.totalVolume), label: 'Volume'),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color onContainer = theme.colorScheme.onPrimaryContainer;
    return Expanded(
      child: Column(
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: onContainer,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: onContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 32,
      color: color.withValues(alpha: 0.25),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.fitness_center,
            size: 64,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            'No workouts yet',
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            "Tap 'Log workout' to record your first exercise, sets, and reps.",
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.store, required this.entry});

  final WorkoutStore store;
  final WorkoutEntry entry;

  Future<void> _addSet(BuildContext context) async {
    final ExerciseSet? last =
        entry.sets.isNotEmpty ? entry.sets.last : null;
    final _SetDraft? draft = await showDialog<_SetDraft>(
      context: context,
      builder: (BuildContext dialogContext) {
        return _AddSetDialog(
          exercise: entry.exercise,
          initialReps: last?.reps ?? 10,
          initialWeight: last?.weight ?? 0,
        );
      },
    );

    if (draft != null) {
      store.addSet(entry.id, reps: draft.reps, weight: draft.weight);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final String volumeLabel = entry.totalVolume > 0
        ? '${formatVolume(entry.totalVolume)} kg total volume'
        : 'Bodyweight';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: const Icon(Icons.fitness_center, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        entry.exercise,
                        style: theme.textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${formatWorkoutDate(entry.performedAt)} · '
                        '${entry.sets.length} sets · '
                        '${entry.totalReps} reps',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Workout options',
                  onSelected: (String value) {
                    switch (value) {
                      case 'add-set':
                        _addSet(context);
                        break;
                      case 'remove-set':
                        store.removeLastSet(entry.id);
                        break;
                      case 'delete':
                        store.removeWorkout(entry.id);
                        break;
                    }
                  },
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                    const PopupMenuItem<String>(
                      value: 'add-set',
                      child: Text('Add set'),
                    ),
                    PopupMenuItem<String>(
                      value: 'remove-set',
                      enabled: entry.sets.isNotEmpty,
                      child: const Text('Remove last set'),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem<String>(
                      value: 'delete',
                      child: Text('Delete workout'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (entry.sets.isEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 4),
                child: Text(
                  'No sets yet',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (int i = 0; i < entry.sets.length; i++)
                    Chip(
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize:
                          MaterialTapTargetSize.shrinkWrap,
                      label: Text(
                        'Set ${i + 1}: ${entry.sets[i].reps} × '
                        '${formatWeight(entry.sets[i].weight)}',
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 4),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    volumeLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _addSet(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add set'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SetDraft {
  const _SetDraft({required this.reps, required this.weight});

  final int reps;
  final double weight;
}

class _AddSetDialog extends StatefulWidget {
  const _AddSetDialog({
    required this.exercise,
    required this.initialReps,
    required this.initialWeight,
  });

  final String exercise;
  final int initialReps;
  final double initialWeight;

  @override
  State<_AddSetDialog> createState() => _AddSetDialogState();
}

class _AddSetDialogState extends State<_AddSetDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _repsController;
  late final TextEditingController _weightController;

  @override
  void initState() {
    super.initState();
    _repsController = TextEditingController(text: '${widget.initialReps}');
    _weightController =
        TextEditingController(text: weightToInput(widget.initialWeight));
  }

  @override
  void dispose() {
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _SetDraft(
        reps: parseReps(_repsController.text),
        weight: parseWeight(_weightController.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add set to ${widget.exercise}'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextFormField(
              controller: _repsController,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Reps',
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                if (parseReps(value ?? '') < 1) {
                  return 'Enter 1 or more reps';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _weightController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Weight (kg)',
                helperText: 'Use 0 for bodyweight',
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                final String raw = value?.trim() ?? '';
                if (raw.isEmpty) return null;
                if (double.tryParse(raw.replaceAll(',', '.')) == null) {
                  return 'Enter a number';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Add set'),
        ),
      ],
    );
  }
}
