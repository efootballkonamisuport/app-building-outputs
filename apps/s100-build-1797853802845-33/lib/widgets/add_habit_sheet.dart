import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../theme/app_theme.dart';

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) async {
  final HabitDraft? draft = await showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => const AddHabitSheet(),
  );
  if (draft == null) return;
  HapticFeedback.lightImpact();
  store.addHabit(draft.name, draft.emoji, draft.colorIndex);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('${draft.name} added to your day')),
  );
}

const List<String> habitEmojis = <String>[
  '💧',
  '📖',
  '🏃',
  '🧘',
  '🥗',
  '😴',
  '✍️',
  '🎯',
];

class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.emoji,
    required this.colorIndex,
  });

  final String name;
  final String emoji;
  final int colorIndex;
}

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key});

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  String _emoji = habitEmojis.first;
  int _colorIndex = 0;
  bool _canSave = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    final canSave = _controller.text.trim().isNotEmpty;
    if (canSave != _canSave) {
      setState(() => _canSave = canSave);
    }
  }

  void _save() {
    if (!_canSave) return;
    Navigator.of(context).pop(
      HabitDraft(
        name: _controller.text.trim(),
        emoji: _emoji,
        colorIndex: _colorIndex,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('New habit', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'Small daily actions add up.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              autofocus: true,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for 5 minutes',
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            Text('Pick an icon', style: theme.textTheme.labelLarge),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: habitEmojis.map((String emoji) {
                final selected = emoji == _emoji;
                return ChoiceChip(
                  label: Text(emoji, style: const TextStyle(fontSize: 20)),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _emoji = emoji),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Pick a color', style: theme.textTheme.labelLarge),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: List<Widget>.generate(habitAccents.length, (int index) {
                return _ColorDot(
                  color: habitAccents[index],
                  selected: index == _colorIndex,
                  onTap: () => setState(() => _colorIndex = index),
                );
              }),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _canSave ? _save : null,
              child: const Text('Add habit'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final checkColor =
        color.computeLuminance() > 0.5 ? Colors.black87 : Colors.white;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Accent color',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? scheme.onSurface : Colors.transparent,
              width: 3,
            ),
          ),
          child:
              selected ? Icon(Icons.check, size: 22, color: checkColor) : null,
        ),
      ),
    );
  }
}
