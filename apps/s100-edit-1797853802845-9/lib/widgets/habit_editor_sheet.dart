import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';

const Map<String, String> habitEmojiLabels = <String, String>{
  '💧': 'Water',
  '🧘': 'Calm',
  '📖': 'Reading',
  '🧹': 'Tidying',
  '🏃': 'Movement',
  '🥗': 'Nourishing food',
  '😴': 'Sleep',
  '✍️': 'Journaling',
  '🎧': 'Music',
  '🌿': 'Outdoors',
};

Future<void> showHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (BuildContext sheetContext) {
      return HabitEditorSheet(store: store, habit: habit);
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.store,
    this.habit,
  });

  final HabitStore store;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _selectedEmoji;
  late int _selectedTone;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _selectedEmoji = habit?.emoji ?? '🌿';
    _selectedTone = (habit?.toneIndex ?? 0) % habitTones.length;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  List<String> _emojiOptions() {
    final options = habitEmojiLabels.keys.toList();
    if (!options.contains(_selectedEmoji)) {
      options.insert(0, _selectedEmoji);
    }
    return options;
  }

  void _save() {
    FocusScope.of(context).unfocus();
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    final name = _nameController.text.trim();
    final habit = widget.habit;
    if (habit == null) {
      widget.store.addHabit(
        name: name,
        emoji: _selectedEmoji,
        toneIndex: _selectedTone,
      );
    } else {
      widget.store.updateHabit(
        habit.id,
        name: name,
        emoji: _selectedEmoji,
        toneIndex: _selectedTone,
      );
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  void _delete() {
    final habit = widget.habit;
    if (habit == null) return;
    final store = widget.store;
    final messenger = ScaffoldMessenger.of(context);
    final removal = store.removeHabit(habit.id);
    Navigator.of(context).pop();
    if (removal == null) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${removal.habit.name} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(removal),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        minChildSize: 0.55,
        maxChildSize: 0.96,
        builder: (BuildContext context, ScrollController scrollController) {
          return Material(
            color: scheme.surfaceContainerLow,
            clipBehavior: Clip.antiAlias,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SafeArea(
              top: false,
              child: ListView(
                controller: scrollController,
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _isEditing ? 'Edit habit' : 'New habit',
                    style: textTheme.headlineSmall?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'A small action you want to repeat every day.',
                    style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 20),
                  Form(
                    key: _formKey,
                    child: TextFormField(
                      controller: _nameController,
                      maxLength: 40,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      onFieldSubmitted: (_) => _save(),
                      decoration: const InputDecoration(
                        labelText: 'Habit name',
                        hintText: 'e.g. Take a 10 minute walk',
                        prefixIcon: Icon(Icons.edit_outlined),
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Give this habit a short name.';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pick an icon',
                    style: textTheme.titleSmall?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _emojiOptions().map(_buildEmojiChoice).toList(),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Pick a color',
                    style: textTheme.titleSmall?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 4,
                    runSpacing: 8,
                    children: List<Widget>.generate(habitTones.length, _buildToneChoice),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: Icon(_isEditing ? Icons.check_rounded : Icons.add_rounded),
                      label: Text(_isEditing ? 'Save changes' : 'Add habit'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      if (_isEditing)
                        TextButton.icon(
                          onPressed: _delete,
                          style: TextButton.styleFrom(foregroundColor: scheme.error),
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Delete habit'),
                        )
                      else
                        const SizedBox.shrink(),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmojiChoice(String emoji) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _selectedEmoji == emoji;
    final label = habitEmojiLabels[emoji] ?? 'Custom';

    return Semantics(
      button: true,
      selected: selected,
      label: '$label icon',
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: Material(
          color: selected ? scheme.primaryContainer : scheme.surfaceContainerHighest,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedEmoji = emoji);
            },
            child: SizedBox(
              width: 52,
              height: 52,
              child: Center(
                child: MediaQuery.withNoTextScaling(
                  child: Text(emoji, style: const TextStyle(fontSize: 24, height: 1)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildToneChoice(int index) {
    final scheme = Theme.of(context).colorScheme;
    final tone = habitTones[index];
    final selected = _selectedTone == index;

    return Semantics(
      button: true,
      selected: selected,
      label: '${tone.label} color',
      excludeSemantics: true,
      child: Tooltip(
        message: tone.label,
        excludeFromSemantics: true,
        child: InkResponse(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _selectedTone = index);
          },
          radius: 24,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                width: selected ? 42 : 38,
                height: selected ? 42 : 38,
                decoration: BoxDecoration(
                  color: tone.seed,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? scheme.onSurface : Colors.transparent,
                    width: 2.5,
                  ),
                ),
                child: selected
                    ? const Icon(Icons.check_rounded, size: 20, color: Colors.white)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
