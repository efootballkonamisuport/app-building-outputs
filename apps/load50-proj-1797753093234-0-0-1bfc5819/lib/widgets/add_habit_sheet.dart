import 'package:flutter/material.dart';

class AddHabitResult {
  const AddHabitResult({
    required this.name,
    required this.emoji,
    required this.color,
  });

  final String name;
  final String emoji;
  final Color color;
}

const List<String> habitEmojis = <String>[
  '🧘',
  '📖',
  '💧',
  '🏃',
  '🥗',
  '😴',
  '🎸',
  '✍️',
];

const List<(Color, String)> habitColors = <(Color, String)>[
  (Color(0xFF2E7D6B), 'Teal'),
  (Color(0xFF5B5F97), 'Indigo'),
  (Color(0xFF3B6EA5), 'Blue'),
  (Color(0xFFB26A2F), 'Amber'),
  (Color(0xFFA84E6B), 'Rose'),
  (Color(0xFF4F7A3A), 'Green'),
];

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key});

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  String _emoji = habitEmojis.first;
  Color _color = habitColors.first.$1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSubmit => _controller.text.trim().isNotEmpty;

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(
      AddHabitResult(name: name, emoji: _emoji, color: _color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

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
            Text('New habit', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'Small steps, every day.',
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
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Read 10 pages',
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            Text('Pick an icon', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final emoji in habitEmojis)
                  ChoiceChip(
                    label: Text(
                      emoji,
                      style: const TextStyle(fontSize: 20),
                    ),
                    selected: _emoji == emoji,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _emoji = emoji),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Pick a color', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                for (final option in habitColors)
                  _ColorDot(
                    color: option.$1,
                    label: option.$2,
                    selected: _color == option.$1,
                    onTap: () => setState(() => _color = option.$1),
                  ),
              ],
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

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final checkColor =
        color.computeLuminance() > 0.55 ? Colors.black : Colors.white;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label color',
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: SizedBox(
          width: 46,
          height: 46,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? Theme.of(context).colorScheme.onSurface
                      : Colors.transparent,
                  width: 2.5,
                ),
              ),
              child: selected
                  ? Icon(Icons.check_rounded, size: 20, color: checkColor)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
