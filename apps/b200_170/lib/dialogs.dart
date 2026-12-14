import 'package:flutter/material.dart';

import 'models.dart';

class SetResult {
  const SetResult(this.weight, this.reps);

  final double weight;
  final int reps;
}

Future<SetResult?> showSetDialog(
  BuildContext context, {
  String title = 'Add set',
  double weight = 0,
  int reps = 0,
}) {
  return showDialog<SetResult>(
    context: context,
    builder: (context) => _SetDialog(
      title: title,
      initialWeight: weight,
      initialReps: reps,
    ),
  );
}

class _SetDialog extends StatefulWidget {
  const _SetDialog({
    required this.title,
    required this.initialWeight,
    required this.initialReps,
  });

  final String title;
  final double initialWeight;
  final int initialReps;

  @override
  State<_SetDialog> createState() => _SetDialogState();
}

class _SetDialogState extends State<_SetDialog> {
  late final TextEditingController _weight = TextEditingController(
    text: widget.initialWeight > 0 ? formatWeight(widget.initialWeight) : '',
  );
  late final TextEditingController _reps = TextEditingController(
    text: widget.initialReps > 0 ? '${widget.initialReps}' : '',
  );
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final weight = double.tryParse(_weight.text.trim()) ?? 0;
    final reps = int.tryParse(_reps.text.trim()) ?? 0;
    Navigator.of(context).pop(SetResult(weight, reps));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _weight,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Weight (kg)',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final parsed = double.tryParse((value ?? '').trim());
                if (parsed == null || parsed < 0) {
                  return 'Enter a valid weight';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _reps,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Reps',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final parsed = int.tryParse((value ?? '').trim());
                if (parsed == null || parsed <= 0) {
                  return 'Enter a valid rep count';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

Future<String?> showNameDialog(
  BuildContext context, {
  String title = 'Add exercise',
  String initial = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _NameDialog(title: title, initial: initial),
  );
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.title, required this.initial});

  final String title;
  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _name =
      TextEditingController(text: widget.initial);
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    Navigator.of(context).pop(_name.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Exercise name',
            hintText: 'e.g. Overhead Press',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if ((value ?? '').trim().isEmpty) {
              return 'Enter an exercise name';
            }
            return null;
          },
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
