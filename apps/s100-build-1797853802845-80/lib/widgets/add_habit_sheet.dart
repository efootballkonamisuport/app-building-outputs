import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';

typedef IconChoice = ({String label, IconData icon});

const List<IconChoice> habitIconChoices = <IconChoice>[
  (label: 'Water', icon: Icons.water_drop_outlined),
  (label: 'Read', icon: Icons.menu_book_outlined),
  (label: 'Walk', icon: Icons.directions_walk_outlined),
  (label: 'Calm', icon: Icons.self_improvement_outlined),
  (label: 'Sleep', icon: Icons.bedtime_outlined),
  (label: 'Journal', icon: Icons.edit_note_outlined),
  (label: 'Music', icon: Icons.music_note_outlined),
  (label: 'Move', icon: Icons.fitness_center_outlined),
];

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) {
  HapticFeedback.lightImpact();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext sheetContext) => AddHabitSheet(store: store),
  );
}

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key, required this.store});

  final HabitStore store;

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  final TextEditingController _nameController = TextEditingController();
  IconData _selectedIcon = habitIconChoices.first.icon;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onNameChanged);
  }

  @override
  void dispose() {
    _nameController
      ..removeListener(_onNameChanged)
      ..dispose();
    super.dispose();
  }

  void _onNameChanged() => setState(() {});

  bool get _canSubmit => _nameController.text.trim().isNotEmpty;

  void _submit() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      return;
    }
    widget.store.addHabit(name: name, icon: _selectedIcon);
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'New habit',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pick something small enough to do today.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'For example, read 10 pages',
                prefixIcon: Icon(Icons.add_task_rounded),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Choose an icon',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: habitIconChoices.map((IconChoice choice) {
                final bool selected = choice.icon == _selectedIcon;
                return ChoiceChip(
                  avatar: Icon(choice.icon, size: 20),
                  label: Text(choice.label),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedIcon = choice.icon);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _canSubmit ? _submit : null,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add habit'),
            ),
          ],
        ),
      ),
    );
  }
}
