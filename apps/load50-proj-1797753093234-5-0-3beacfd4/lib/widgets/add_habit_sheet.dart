import 'package:flutter/material.dart';

import '../models/habit.dart';

const List<String> habitEmojis = <String>[
  '🏃',
  '📖',
  '💧',
  '🧘',
  '🥗',
  '😴',
  '🎸',
  '✍️',
  '🌱',
  '🧹',
  '🚲',
  '☀️',
];

const List<int> habitColors = <int>[
  0xFF2E7D6B,
  0xFF4F5BD5,
  0xFFB45309,
  0xFF9C3D6B,
  0xFF3A6EA5,
  0xFF5E6B2E,
];

Future<HabitDraft?> showAddHabitSheet(BuildContext context) {
  return showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext context) => const AddHabitSheet(),
  );
}

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key});

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  String _emoji = habitEmojis.first;
  int _colorValue = habitColors.first;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSubmit => _controller.text.trim().isNotEmpty;

  void _submit() {
    if (!_canSubmit) {
      return;
    }
    Navigator.of(context).pop(
      HabitDraft(
        name: _controller.text.trim(),
        emoji: _emoji,
        colorValue: _colorValue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('New habit', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'Small steps, checked off daily.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for five minutes',
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            Text('Pick an icon', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: habitEmojis.map((String emoji) {
                final bool selected = emoji == _emoji;
                return ChoiceChip(
                  label: Text(emoji, style: const TextStyle(fontSize: 20)),
                  selected: selected,
                  onSelected: (_) => setState(() => _emoji = emoji),
                  tooltip: 'Choose icon $emoji',
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Pick a color', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: habitColors.map((int value) {
                final bool selected = value == _colorValue;
                final Color color = Color(value);
                return Semantics(
                  button: true,
                  selected: selected,
                  label: 'Habit color',
                  child: InkResponse(
                    onTap: () => setState(() => _colorValue = value),
                    radius: 28,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color:
                              selected ? scheme.onSurface : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: selected
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 22,
                            )
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _canSubmit ? _submit : null,
              icon: const Icon(Icons.add),
              label: const Text('Add habit'),
            ),
          ],
        ),
      ),
    );
  }
}
