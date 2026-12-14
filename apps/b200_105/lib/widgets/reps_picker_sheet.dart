import 'package:flutter/material.dart';

class RepsPickerSheet extends StatefulWidget {
  const RepsPickerSheet({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.initialReps,
  });

  final String title;
  final String actionLabel;
  final int initialReps;

  @override
  State<RepsPickerSheet> createState() => _RepsPickerSheetState();
}

class _RepsPickerSheetState extends State<RepsPickerSheet> {
  static const List<int> _presets = <int>[5, 8, 10, 12, 15, 20];

  late int _reps = widget.initialReps.clamp(1, 100);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              widget.title,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Choose how many reps to log.',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                IconButton.filledTonal(
                  tooltip: 'Decrease reps',
                  onPressed:
                      _reps > 1 ? () => setState(() => _reps -= 1) : null,
                  icon: const Icon(Icons.remove),
                ),
                const SizedBox(width: 24),
                SizedBox(
                  width: 96,
                  child: Column(
                    children: <Widget>[
                      Text(
                        '$_reps',
                        style: textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'reps',
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                IconButton.filledTonal(
                  tooltip: 'Increase reps',
                  onPressed:
                      _reps < 100 ? () => setState(() => _reps += 1) : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: _presets
                  .map(
                    (preset) => ChoiceChip(
                      label: Text('$preset'),
                      selected: _reps == preset,
                      onSelected: (_) => setState(() => _reps = preset),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_reps),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: Text(widget.actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
