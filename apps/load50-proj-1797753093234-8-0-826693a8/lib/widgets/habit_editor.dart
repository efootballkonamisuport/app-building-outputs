import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../state/habit_store.dart';

const List<(String, String)> habitEmojis = <(String, String)>[
  ('💧', 'Water'),
  ('📖', 'Read'),
  ('🏃', 'Run'),
  ('🚶', 'Walk'),
  ('🧘', 'Meditate'),
  ('🌙', 'Sleep'),
  ('🥗', 'Eat well'),
  ('💪', 'Exercise'),
  ('✍️', 'Journal'),
  ('🎧', 'Podcast'),
  ('🧹', 'Tidy up'),
  ('☀️', 'Morning light'),
];

Future<void> showHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: _HabitEditorSheet(store: store, habit: habit),
      );
    },
  );
}

class _HabitEditorSheet extends StatefulWidget {
  const _HabitEditorSheet({required this.store, this.habit});

  final HabitStore store;
  final Habit? habit;

  @override
  State<_HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<_HabitEditorSheet> {
  late final TextEditingController _nameController;
  late String _emoji;
  String? _error;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _emoji = widget.habit?.emoji ?? habitEmojis.first.$1;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give this habit a short name.');
      return;
    }
    if (_isEditing) {
      widget.store.updateHabit(widget.habit!, name: name, emoji: _emoji);
    } else {
      widget.store.addHabit(name: name, emoji: _emoji);
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            _isEditing ? 'Edit habit' : 'New habit',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _isEditing
                ? 'Update the name or pick a different symbol.'
                : 'Small steps, repeated daily. Keep it easy to start.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _nameController,
            autofocus: !_isEditing,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLength: 40,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Read 10 pages',
              errorText: _error,
              prefixIcon: const Icon(Icons.edit_outlined),
            ),
          ),
          const SizedBox(height: 12),
          Text('Pick a symbol', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final (String emoji, String label) in habitEmojis)
                Semantics(
                  label: label,
                  button: true,
                  selected: _emoji == emoji,
                  child: ChoiceChip(
                    label: Text(
                      emoji,
                      style: const TextStyle(fontSize: 20),
                    ),
                    tooltip: label,
                    selected: _emoji == emoji,
                    showCheckmark: false,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 8,
                    ),
                    onSelected: (_) {
                      setState(() => _emoji = emoji);
                      HapticFeedback.selectionClick();
                    },
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _save,
            icon: Icon(_isEditing ? Icons.check : Icons.add),
            label: Text(_isEditing ? 'Save changes' : 'Add habit'),
          ),
        ],
      ),
    );
  }
}
