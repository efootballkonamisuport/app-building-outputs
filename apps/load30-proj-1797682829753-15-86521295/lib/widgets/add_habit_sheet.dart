import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';

const List<IconData> _habitIcons = <IconData>[
  Icons.water_drop_outlined,
  Icons.menu_book_outlined,
  Icons.directions_walk,
  Icons.self_improvement,
  Icons.bedtime_outlined,
  Icons.fitness_center,
  Icons.brush_outlined,
  Icons.music_note_outlined,
  Icons.local_cafe_outlined,
  Icons.eco_outlined,
  Icons.spa_outlined,
  Icons.savings_outlined,
];

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) async {
  HapticFeedback.mediumImpact();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: _AddHabitSheet(store: store),
    ),
  );
}

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet({required this.store});

  final HabitStore store;

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  int _selectedIcon = 0;
  bool _showError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _showError = true);
      return;
    }
    widget.store.addHabit(name: name, icon: _habitIcons[_selectedIcon]);
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text('New habit', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'Small daily actions add up. Give your habit a name and an icon.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            onChanged: (_) {
              if (_showError) {
                setState(() => _showError = false);
              }
            },
            decoration: InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Drink a glass of water',
              errorText: _showError ? 'Give your habit a name' : null,
            ),
          ),
          const SizedBox(height: 24),
          Text('Choose an icon', style: theme.textTheme.titleSmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List<Widget>.generate(_habitIcons.length, (index) {
              final selected = index == _selectedIcon;
              return Semantics(
                button: true,
                selected: selected,
                label: 'Habit icon ${index + 1}',
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedIcon = index);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: selected
                          ? scheme.primaryContainer
                          : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? scheme.primary : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      _habitIcons[index],
                      color: selected
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.add),
              label: const Text('Add habit'),
            ),
          ),
        ],
      ),
    );
  }
}
