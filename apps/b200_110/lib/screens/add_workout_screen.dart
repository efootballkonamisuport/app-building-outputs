import 'package:flutter/material.dart';

import '../state/workout_store.dart';
import '../utils/formatters.dart';

const List<String> _quickPicks = <String>[
  'Bench Press',
  'Back Squat',
  'Deadlift',
  'Overhead Press',
  'Barbell Row',
  'Pull-up',
];

class AddWorkoutScreen extends StatefulWidget {
  const AddWorkoutScreen({super.key, required this.store});

  final WorkoutStore store;

  @override
  State<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _exerciseController = TextEditingController();
  final TextEditingController _weightController =
      TextEditingController(text: '0');

  int _sets = 3;
  int _reps = 10;

  @override
  void dispose() {
    _exerciseController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    widget.store.addWorkout(
      exercise: _exerciseController.text,
      sets: _sets,
      reps: _reps,
      weight: parseWeight(_weightController.text),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('New workout')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: <Widget>[
            TextFormField(
              controller: _exerciseController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Exercise',
                hintText: 'e.g. Bench Press',
                prefixIcon: Icon(Icons.fitness_center),
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Name the exercise';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text('Quick picks', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String name in _quickPicks)
                  ActionChip(
                    label: Text(name),
                    onPressed: () {
                      setState(() {
                        _exerciseController.text = name;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: <Widget>[
                    _CounterTile(
                      label: 'Sets',
                      helper: 'Working sets',
                      value: _sets,
                      min: 1,
                      max: 20,
                      onChanged: (int value) =>
                          setState(() => _sets = value),
                    ),
                    const Divider(height: 1),
                    _CounterTile(
                      label: 'Reps',
                      helper: 'Reps per set',
                      value: _reps,
                      min: 1,
                      max: 100,
                      onChanged: (int value) =>
                          setState(() => _reps = value),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _weightController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Weight per set (kg)',
                helperText: 'Use 0 for bodyweight exercises',
                prefixIcon: Icon(Icons.scale_outlined),
                suffixText: 'kg',
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                final String raw = value?.trim() ?? '';
                if (raw.isEmpty) return null;
                final double? parsed =
                    double.tryParse(raw.replaceAll(',', '.'));
                if (parsed == null || parsed < 0) {
                  return 'Enter 0 or a positive number';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            Card(
              margin: EdgeInsets.zero,
              color: colors.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.summarize_outlined,
                      color: colors.onSecondaryContainer,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '$_sets sets × $_reps reps = '
                        '${_sets * _reps} total reps',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              icon: const Icon(Icons.check),
              label: const Text('Save workout'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CounterTile extends StatelessWidget {
  const _CounterTile({
    required this.label,
    required this.helper,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String helper;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: theme.textTheme.titleSmall),
                Text(
                  helper,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: value > min ? () => onChanged(value - 1) : null,
            tooltip: 'Decrease $label',
            icon: const Icon(Icons.remove_circle_outline),
          ),
          SizedBox(
            width: 44,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          ),
          IconButton(
            onPressed: value < max ? () => onChanged(value + 1) : null,
            tooltip: 'Increase $label',
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}
