import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'habit.dart';

const List<String> emojiChoices = [
  '💧',
  '📚',
  '🏃',
  '🧘',
  '📝',
  '🌿',
  '🎯',
  '😴',
  '🥗',
  '🎨',
  '🧹',
  '☀️',
];

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) {
  final scheme = Theme.of(context).colorScheme;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: scheme.surfaceContainerLow,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.68,
          minChildSize: 0.5,
          maxChildSize: 0.92,
          snap: true,
          snapSizes: const [0.68, 0.92],
          builder: (context, scrollController) {
            return _AddHabitForm(
              store: store,
              scrollController: scrollController,
            );
          },
        ),
      );
    },
  );
}

class _AddHabitForm extends StatefulWidget {
  const _AddHabitForm({required this.store, required this.scrollController});

  final HabitStore store;
  final ScrollController scrollController;

  @override
  State<_AddHabitForm> createState() => _AddHabitFormState();
}

class _AddHabitFormState extends State<_AddHabitForm> {
  final TextEditingController _nameController = TextEditingController();
  String _selectedEmoji = emojiChoices.first;
  bool _canSubmit = false;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_handleNameChanged);
  }

  @override
  void dispose() {
    _nameController
      ..removeListener(_handleNameChanged)
      ..dispose();
    super.dispose();
  }

  void _handleNameChanged() {
    final canSubmit = _nameController.text.trim().isNotEmpty;
    if (canSubmit != _canSubmit) {
      setState(() => _canSubmit = canSubmit);
    }
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      return;
    }
    widget.store.addHabit(name: name, emoji: _selectedEmoji);
    HapticFeedback.lightImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            controller: widget.scrollController,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'New habit',
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose a symbol and a short name. You can check it off each day.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _nameController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  maxLength: 40,
                  onSubmitted: (_) {
                    if (_canSubmit) {
                      _submit();
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Habit name',
                    hintText: 'e.g. Stretch for five minutes',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Symbol', style: textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final emoji in emojiChoices)
                      ChoiceChip(
                        label: Text(
                          emoji,
                          textScaler: TextScaler.noScaling,
                          style: const TextStyle(fontSize: 20),
                        ),
                        selected: _selectedEmoji == emoji,
                        showCheckmark: false,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedEmoji = emoji);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _canSubmit ? _submit : null,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Add habit'),
            ),
          ),
        ),
      ],
    );
  }
}
