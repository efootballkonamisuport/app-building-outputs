import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ExerciseDraft {
  const ExerciseDraft({
    required this.name,
    required this.reps,
    required this.weight,
  });

  final String name;
  final int reps;
  final double weight;
}

class SetDraft {
  const SetDraft({required this.reps, required this.weight});

  final int reps;
  final double weight;
}

Future<ExerciseDraft?> showExerciseDialog(BuildContext context) async {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final repsController = TextEditingController(text: '8');
  final weightController = TextEditingController(text: '0');

  final draft = await showDialog<ExerciseDraft>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Add exercise'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextFormField(
                controller: nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Exercise',
                  hintText: 'e.g. Bench press',
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Enter a name'
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: repsController,
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: const InputDecoration(labelText: 'Reps'),
                      validator: (value) {
                        final reps = int.tryParse(value ?? '');
                        return (reps == null || reps <= 0) ? 'Reps > 0' : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: weightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Weight (kg)',
                        hintText: '0',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(dialogContext).pop(
                  ExerciseDraft(
                    name: nameController.text.trim(),
                    reps: int.parse(repsController.text.trim()),
                    weight: double.tryParse(weightController.text.trim()) ?? 0,
                  ),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      );
    },
  );

  nameController.dispose();
  repsController.dispose();
  weightController.dispose();
  return draft;
}

Future<SetDraft?> showSetDialog(
  BuildContext context, {
  required String exerciseName,
  int initialReps = 8,
  double initialWeight = 0,
}) async {
  final formKey = GlobalKey<FormState>();
  final repsController = TextEditingController(text: '$initialReps');
  final weightController = TextEditingController(
    text: initialWeight % 1 == 0
        ? initialWeight.toStringAsFixed(0)
        : initialWeight.toStringAsFixed(1),
  );

  final draft = await showDialog<SetDraft>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text('Add set · $exerciseName'),
        content: Form(
          key: formKey,
          child: Row(
            children: <Widget>[
              Expanded(
                child: TextFormField(
                  controller: repsController,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: const InputDecoration(labelText: 'Reps'),
                  validator: (value) {
                    final reps = int.tryParse(value ?? '');
                    return (reps == null || reps <= 0) ? 'Reps > 0' : null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: weightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Weight (kg)',
                    hintText: '0',
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(dialogContext).pop(
                  SetDraft(
                    reps: int.parse(repsController.text.trim()),
                    weight: double.tryParse(weightController.text.trim()) ?? 0,
                  ),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      );
    },
  );

  repsController.dispose();
  weightController.dispose();
  return draft;
}
