import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'habit_store.dart';

class HabitColorOption {
  const HabitColorOption(this.name, this.color);

  final String name;
  final Color color;
}

const habitEmojiOptions = <String>[
  '💧',
  '🏃',
  '📖',
  '🧘',
  '🥗',
  '😴',
  '🎯',
  '✍️',
  '🌿',
  '🎸',
];

const habitColorOptions = <HabitColorOption>[
  HabitColorOption('Teal', Color(0xFF00796B)),
  HabitColorOption('Amber', Color(0xFFB05B00)),
  HabitColorOption('Violet', Color(0xFF6750A4)),
  HabitColorOption('Blue', Color(0xFF0061A4)),
  HabitColorOption('Rose', Color(0xFF9C414F)),
  HabitColorOption('Green', Color(0xFF3F6B3A)),
];

Future<HabitDraft?> showHabitComposer(
  BuildContext context, {
  HabitDraft? initial,
}) {
  return showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierLabel: 'Close habit editor',
    builder: (context) => HabitComposer(initial: initial),
  );
}

Future<void> addHabitFlow(BuildContext context, HabitStore store) async {
  HapticFeedback.selectionClick();
  final draft = await showHabitComposer(context);
  if (draft == null || !context.mounted) {
    return;
  }
  store.addHabit(draft);
  HapticFeedback.mediumImpact();
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    const SnackBar(content: Text('Habit added.')),
  );
}

Future<void> editHabitFlow(
  BuildContext context,
  HabitStore store,
  Habit habit,
) async {
  HapticFeedback.selectionClick();
  final draft = await showHabitComposer(
    context,
    initial: HabitDraft(name: habit.name, emoji: habit.emoji, color: habit.color),
  );
  if (draft == null || !context.mounted) {
    return;
  }
  store.updateHabit(habit.id, draft);
  HapticFeedback.mediumImpact();
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    const SnackBar(content: Text('Habit updated.')),
  );
}

class HabitComposer extends StatefulWidget {
  const HabitComposer({super.key, this.initial});

  final HabitDraft? initial;

  @override
  State<HabitComposer> createState() => _HabitComposerState();
}

class _HabitComposerState extends State<HabitComposer> {
  late final TextEditingController _nameController;
  late String _emoji;
  late Color _color;
  String? _error;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial?.name ?? '');
    _emoji = widget.initial?.emoji ?? habitEmojiOptions.first;
    _color = widget.initial?.color ?? habitColorOptions.first.color;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give your habit a short name.');
      HapticFeedback.lightImpact();
      return;
    }
    Navigator.of(context).pop(
      HabitDraft(name: name, emoji: _emoji, color: _color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final title = _isEditing ? 'Edit habit' : 'New habit';
    final subtitle = _isEditing
        ? 'Adjust the name, icon, or color.'
        : 'A small action you can repeat every day.';

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.82,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      snap: true,
      snapSizes: const [0.82, 0.95],
      builder: (context, scrollController) {
        return Material(
          color: scheme.surfaceContainerLow,
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: EdgeInsets.fromLTRB(
              24,
              10,
              24,
              24 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        _isEditing ? Icons.edit_outlined : Icons.add_task,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _nameController,
                  maxLength: 36,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) {
                    if (_error != null) {
                      setState(() => _error = null);
                    }
                  },
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: 'Habit name',
                    hintText: 'e.g. Stretch for five minutes',
                    errorText: _error,
                    counterText: '',
                    prefixIcon: const Icon(Icons.edit_outlined),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Pick an icon',
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final emoji in habitEmojiOptions)
                      ChoiceChip(
                        label: Text(
                          emoji,
                          textScaler: TextScaler.noScaling,
                          style: const TextStyle(fontSize: 20),
                        ),
                        selected: _emoji == emoji,
                        showCheckmark: false,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _emoji = emoji);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Pick a color',
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final option in habitColorOptions)
                      Semantics(
                        button: true,
                        selected: _color == option.color,
                        label: '${option.name} color',
                        child: InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _color = option.color);
                          },
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: Center(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: option.color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _color == option.color
                                        ? scheme.onSurface
                                        : scheme.outlineVariant,
                                    width: _color == option.color ? 2.5 : 1,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: _color == option.color
                                    ? Icon(
                                        Icons.check,
                                        size: 20,
                                        color: option.color.computeLuminance() > 0.5
                                            ? Colors.black
                                            : Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submit,
                    icon: Icon(_isEditing ? Icons.check : Icons.add_task),
                    label: Text(_isEditing ? 'Save changes' : 'Add habit'),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
