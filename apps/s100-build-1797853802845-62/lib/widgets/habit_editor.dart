import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';

class HabitEditorResult {
  const HabitEditorResult({
    required this.name,
    required this.emoji,
    this.delete = false,
  });

  final String name;
  final String emoji;
  final bool delete;
}

const Map<String, String> habitEmojiChoices = <String, String>{
  '💧': 'Drink water',
  '📖': 'Read a book',
  '🏃': 'Exercise',
  '🚶': 'Go for a walk',
  '🧘': 'Meditate',
  '🥗': 'Eat well',
  '😴': 'Sleep early',
  '✍️': 'Journal',
  '🎯': 'Focus time',
  '💪': 'Strength training',
  '🧠': 'Learn something',
  '🌿': 'Time outdoors',
};

Future<void> openHabitEditor(BuildContext context, {Habit? habit}) async {
  final HabitStore store = HabitScope.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

  final HabitEditorResult? result =
      await showModalBottomSheet<HabitEditorResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext context) => HabitEditorSheet(habit: habit),
  );

  if (result == null || !context.mounted) {
    return;
  }

  if (result.delete && habit != null) {
    final int index = store.habits.indexOf(habit);
    final Habit removed = store.removeHabit(habit);
    HapticFeedback.mediumImpact();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Habit deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(removed, index),
          ),
        ),
      );
    return;
  }

  if (habit == null) {
    store.addHabit(result.name, result.emoji);
    HapticFeedback.mediumImpact();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${result.name} added to your checklist')),
      );
  } else {
    store.updateHabit(habit, name: result.name, emoji: result.emoji);
    HapticFeedback.selectionClick();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${result.name} updated')),
      );
  }
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController;
  late String _selectedEmoji;
  String? _errorText;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _selectedEmoji = widget.habit?.emoji ?? habitEmojiChoices.keys.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Give your habit a short name');
      return;
    }
    Navigator.of(context).pop(
      HabitEditorResult(name: name, emoji: _selectedEmoji),
    );
  }

  void _delete() {
    final Habit? habit = widget.habit;
    if (habit == null) {
      return;
    }
    Navigator.of(context).pop(
      HabitEditorResult(
        name: habit.name,
        emoji: habit.emoji,
        delete: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              _isEditing ? 'Edit habit' : 'New habit',
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Keep it small enough to do on your busiest day.',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              autofocus: !_isEditing,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              onSubmitted: (_) => _submit(),
              onChanged: (_) {
                if (_errorText != null) {
                  setState(() => _errorText = null);
                }
              },
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'For example, Drink water',
                errorText: _errorText,
                counterText: '',
                prefixIcon: const Icon(Icons.edit_outlined),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Pick an icon',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                for (final MapEntry<String, String> entry
                    in habitEmojiChoices.entries)
                  _EmojiOption(
                    emoji: entry.key,
                    label: entry.value,
                    selected: entry.key == _selectedEmoji,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedEmoji = entry.key);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submit,
              child: Text(_isEditing ? 'Save changes' : 'Add habit'),
            ),
            if (_isEditing) ...<Widget>[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _delete,
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete habit'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmojiOption extends StatelessWidget {
  const _EmojiOption({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final BorderRadius radius = BorderRadius.circular(14);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? scheme.primary : Colors.transparent,
                width: 2,
              ),
            ),
            child: ExcludeSemantics(
              child: Text(emoji, style: const TextStyle(fontSize: 26)),
            ),
          ),
        ),
      ),
    );
  }
}
