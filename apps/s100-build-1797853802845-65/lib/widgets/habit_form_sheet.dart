import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

Future<void> showHabitFormSheet(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
    builder: (context) => _HabitFormSheet(store: store, habit: habit),
  );
}

class _HabitFormSheet extends StatefulWidget {
  const _HabitFormSheet({required this.store, this.habit});

  final HabitStore store;
  final Habit? habit;

  @override
  State<_HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<_HabitFormSheet> {
  static const List<String> _emojis = <String>[
    '💧',
    '🚶',
    '📖',
    '🧘',
    '🏋️',
    '🌿',
    '✍️',
    '🎧',
    '🛌',
    '🍎',
    '🧹',
    '☀️',
  ];

  late final TextEditingController _controller;
  late String _emoji;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.habit?.name ?? '');
    _emoji = widget.habit?.emoji ?? _emojis.first;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give your habit a name.');
      return;
    }
    HapticFeedback.mediumImpact();
    if (widget.habit == null) {
      widget.store.addHabit(name: name, emoji: _emoji);
    } else {
      widget.store.updateHabit(widget.habit!, name: name, emoji: _emoji);
    }
    Navigator.of(context).pop();
  }

  Future<void> _confirmDelete() async {
    final habit = widget.habit;
    if (habit == null) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text(
          '“${habit.name}” and all of its check-ins will be removed.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    widget.store.removeHabit(habit);
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              widget.habit == null ? 'New habit' : 'Edit habit',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              autofocus: widget.habit == null,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              onChanged: (_) {
                if (_error != null) {
                  setState(() => _error = null);
                }
              },
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for 5 minutes',
                errorText: _error,
                prefixIcon: const Icon(Icons.edit_outlined),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Pick an icon',
              style: theme.textTheme.titleSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final emoji in _emojis)
                  ChoiceChip(
                    label: Text(emoji, style: const TextStyle(fontSize: 22)),
                    selected: _emoji == emoji,
                    showCheckmark: false,
                    selectedColor: scheme.secondaryContainer,
                    onSelected: (_) => setState(() => _emoji = emoji),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submit,
              child: Text(widget.habit == null ? 'Add habit' : 'Save changes'),
            ),
            if (widget.habit != null) ...<Widget>[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _confirmDelete,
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
