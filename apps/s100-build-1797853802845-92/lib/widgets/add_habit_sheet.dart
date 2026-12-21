import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';

const List<({String emoji, String label})> kHabitEmojis = [
  (emoji: '🎯', label: 'Goal'),
  (emoji: '💧', label: 'Water'),
  (emoji: '🏃', label: 'Movement'),
  (emoji: '📖', label: 'Reading'),
  (emoji: '🧘', label: 'Calm'),
  (emoji: '🥗', label: 'Meals'),
  (emoji: '😴', label: 'Sleep'),
  (emoji: '✍️', label: 'Journal'),
  (emoji: '🚶', label: 'Walk'),
  (emoji: '☀️', label: 'Morning'),
];

Future<void> showAddHabitSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const AddHabitSheet(),
  );
}

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key});

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  String _selectedEmoji = kHabitEmojis.first.emoji;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSubmit => _controller.text.trim().isNotEmpty;

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    final store = HabitScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    store.addHabit(name: name, emoji: _selectedEmoji);
    HapticFeedback.mediumImpact();
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('"$name" added to your checklist')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'New habit',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pick a small action you can repeat each day.',
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 48,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for 5 minutes',
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Choose an icon',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in kHabitEmojis)
                  ChoiceChip(
                    label: Text(
                      option.emoji,
                      semanticsLabel: option.label,
                      style: const TextStyle(fontSize: 20),
                      textScaler: TextScaler.noScaling,
                    ),
                    tooltip: option.label,
                    selected: _selectedEmoji == option.emoji,
                    showCheckmark: false,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedEmoji = option.emoji);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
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
