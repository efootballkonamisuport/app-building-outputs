import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

const List<String> habitSymbols = <String>[
  '💧',
  '🌿',
  '📖',
  '🧘',
  '🏃',
  '🥗',
  '😴',
  '🎯',
  '🎨',
  '🎵',
  '🧹',
  '☀️',
  '🫶',
  '💪',
];

Future<void> showHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.66,
          minChildSize: 0.48,
          maxChildSize: 0.94,
          snap: true,
          snapSizes: const <double>[0.66, 0.94],
          builder: (context, scrollController) {
            return HabitEditor(
              store: store,
              habit: habit,
              scrollController: scrollController,
            );
          },
        ),
      );
    },
  );
}

class HabitEditor extends StatefulWidget {
  const HabitEditor({
    super.key,
    required this.store,
    required this.scrollController,
    this.habit,
  });

  final HabitStore store;
  final ScrollController scrollController;
  final Habit? habit;

  @override
  State<HabitEditor> createState() => _HabitEditorState();
}

class _HabitEditorState extends State<HabitEditor> {
  late final TextEditingController _nameController;
  late String _symbol;

  bool get _isEditing => widget.habit != null;
  bool get _canSave => _nameController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _symbol = widget.habit?.emoji ?? habitSymbols.first;
    _nameController.addListener(_onTextChanged);
  }

  void _onTextChanged() => setState(() {});

  @override
  void dispose() {
    _nameController.removeListener(_onTextChanged);
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      return;
    }
    HapticFeedback.mediumImpact();
    final habit = widget.habit;
    if (habit == null) {
      widget.store.addHabit(name: name, emoji: _symbol);
    } else {
      widget.store.updateHabit(id: habit.id, name: name, emoji: _symbol);
    }
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final habit = widget.habit;
    if (habit == null) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete this habit?'),
          content: Text(
            '${habit.name} and its check-in history will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      widget.store.deleteHabit(habit.id);
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: <Widget>[
        Text(
          _isEditing ? 'Edit habit' : 'New habit',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Small steps, repeated daily.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          maxLength: 48,
          onSubmitted: (_) => _save(),
          decoration: const InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Drink a glass of water',
            counterText: '',
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Pick a symbol',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: habitSymbols.map((symbol) {
            final selected = symbol == _symbol;
            return Semantics(
              button: true,
              selected: selected,
              label: 'Choose symbol',
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _symbol = symbol);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? scheme.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Text(symbol, style: const TextStyle(fontSize: 22)),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 28),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: _canSave ? _save : null,
                child: Text(_isEditing ? 'Save changes' : 'Add habit'),
              ),
            ),
          ],
        ),
        if (_isEditing) ...<Widget>[
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Delete habit'),
            style: TextButton.styleFrom(foregroundColor: scheme.error),
          ),
        ],
      ],
    );
  }
}
