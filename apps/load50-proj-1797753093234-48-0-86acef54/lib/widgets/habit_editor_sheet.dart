import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker_controller.dart';
import '../theme.dart';
import '../utils/date_utils.dart';

enum HabitEditorOutcome { saved, deleted }

class HabitEditorResult {
  const HabitEditorResult.saved({
    required this.habit,
    required this.isNew,
  })  : outcome = HabitEditorOutcome.saved,
        deletedIndex = null;

  const HabitEditorResult.deleted({
    required this.habit,
    required int index,
  })  : outcome = HabitEditorOutcome.deleted,
        isNew = false,
        deletedIndex = index;

  final HabitEditorOutcome outcome;
  final Habit habit;
  final bool isNew;
  final int? deletedIndex;
}

Future<HabitEditorResult?> showHabitEditor(
  BuildContext context, {
  required HabitTrackerController controller,
  Habit? habit,
}) {
  return showModalBottomSheet<HabitEditorResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (sheetContext) => HabitEditorSheet(
      controller: controller,
      habit: habit,
    ),
  );
}

class _EmojiOption {
  const _EmojiOption(this.emoji, this.label);

  final String emoji;
  final String label;
}

class _AccentOption {
  const _AccentOption(this.label);

  final String label;
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.controller,
    this.habit,
  });

  final HabitTrackerController controller;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  static const List<_EmojiOption> _emojiOptions = [
    _EmojiOption('💧', 'Water'),
    _EmojiOption('🏃', 'Movement'),
    _EmojiOption('📚', 'Reading'),
    _EmojiOption('🧘', 'Calm'),
    _EmojiOption('🥗', 'Food'),
    _EmojiOption('😴', 'Sleep'),
    _EmojiOption('✍️', 'Writing'),
    _EmojiOption('🧹', 'Tidying'),
  ];

  static const List<_AccentOption> _accentOptions = [
    _AccentOption('Indigo'),
    _AccentOption('Teal'),
    _AccentOption('Amber'),
    _AccentOption('Rose'),
    _AccentOption('Sky'),
  ];

  static const List<int> _weekdayOrder = [
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
    DateTime.saturday,
    DateTime.sunday,
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late String _emoji;
  late int _accentIndex;
  late Set<int> _selectedDays;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _titleController = TextEditingController(text: habit?.title ?? '');
    _emoji = habit?.emoji ?? _emojiOptions.first.emoji;
    _accentIndex = habit?.accentIndex ?? 0;
    _selectedDays =
        habit == null ? _weekdayOrder.toSet() : habit.weekdays.toSet();
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _toggleDay(int day) {
    if (_selectedDays.contains(day) && _selectedDays.length == 1) {
      HapticFeedback.selectionClick();
      return;
    }
    setState(() {
      if (!_selectedDays.remove(day)) {
        _selectedDays.add(day);
      }
    });
    HapticFeedback.selectionClick();
  }

  void _save() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final title = _titleController.text.trim();
    final existing = widget.habit;
    final Habit saved;

    if (existing == null) {
      saved = widget.controller.addHabit(
        title: title,
        emoji: _emoji,
        accentIndex: _accentIndex,
        weekdays: _selectedDays,
      );
    } else {
      saved = existing.copyWith(
        title: title,
        emoji: _emoji,
        accentIndex: _accentIndex,
        weekdays: _selectedDays,
      );
      widget.controller.updateHabit(saved);
    }

    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(
      HabitEditorResult.saved(habit: saved, isNew: existing == null),
    );
  }

  void _delete() {
    final existing = widget.habit;
    if (existing == null) return;

    final index =
        widget.controller.habits.indexWhere((habit) => habit.id == existing.id);
    final removed = widget.controller.deleteHabit(existing.id);
    if (removed == null) return;

    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(
      HabitEditorResult.deleted(
        habit: removed,
        index: index < 0 ? 0 : index,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.92,
      minChildSize: 0.55,
      maxChildSize: 0.96,
      snap: true,
      snapSizes: const [0.92],
      builder: (context, scrollController) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

        return Material(
          color: scheme.surfaceContainerLow,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          clipBehavior: Clip.antiAlias,
          child: Form(
            key: _formKey,
            child: ListView(
              controller: scrollController,
              padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  _isEditing ? 'Edit habit' : 'New habit',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isEditing
                      ? 'Adjust the details or days for this habit.'
                      : 'Small, specific habits are easiest to keep.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Habit name',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  autofocus: !_isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  maxLength: 40,
                  onFieldSubmitted: (_) => _save(),
                  decoration: const InputDecoration(
                    hintText: 'e.g. Drink a glass of water',
                    counterText: '',
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) return 'Give your habit a short name.';
                    if (text.length < 2) return 'Use at least 2 characters.';
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  'Icon',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final option in _emojiOptions)
                      _EmojiChoice(
                        option: option,
                        selected: option.emoji == _emoji,
                        onTap: () {
                          setState(() => _emoji = option.emoji);
                          HapticFeedback.selectionClick();
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Color',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (var index = 0;
                        index < HabitAccent.values.length;
                        index++)
                      _ColorChoice(
                        index: index,
                        label: _accentOptions[index].label,
                        selected: _accentIndex == index,
                        onTap: () {
                          setState(() => _accentIndex = index);
                          HapticFeedback.selectionClick();
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Repeat on',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _selectedDays.length == _weekdayOrder.length
                          ? null
                          : () {
                              setState(() {
                                _selectedDays = _weekdayOrder.toSet();
                              });
                              HapticFeedback.selectionClick();
                            },
                      child: const Text('Every day'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final day in _weekdayOrder)
                      _DayChip(
                        day: day,
                        selected: _selectedDays.contains(day),
                        onTap: () => _toggleDay(day),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Pick the days this habit appears in your checklist. Keep at least one day selected.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: Icon(
                      _isEditing ? Icons.check_rounded : Icons.add_rounded,
                    ),
                    label: Text(_isEditing ? 'Save changes' : 'Add habit'),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                    if (_isEditing) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextButton.icon(
                          onPressed: _delete,
                          style: TextButton.styleFrom(
                            foregroundColor: scheme.error,
                          ),
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Delete'),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmojiChoice extends StatelessWidget {
  const _EmojiChoice({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _EmojiOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: '${option.label} icon',
      excludeSemantics: true,
      child: SizedBox(
        width: 56,
        height: 56,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: selected
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHigh,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: selected ? scheme.primary : scheme.outlineVariant,
                  width: selected ? 2 : 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Center(
                  child: Text(
                    option.emoji,
                    style: const TextStyle(fontSize: 26),
                    textScaler: TextScaler.noScaling,
                  ),
                ),
              ),
            ),
            if (selected)
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: scheme.surfaceContainerLow,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 13,
                    color: scheme.onPrimary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.index,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = HabitAccent.of(index);

    return Semantics(
      button: true,
      selected: selected,
      label: '$label color',
      excludeSemantics: true,
      child: SizedBox(
        width: 52,
        height: 52,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: accent.container(theme.brightness),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: selected ? scheme.primary : scheme.outlineVariant,
                  width: selected ? 3 : 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Center(
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: accent.marker(theme.brightness),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
            if (selected)
              Positioned(
                right: -3,
                bottom: -3,
                child: Container(
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: scheme.surfaceContainerLow,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 13,
                    color: scheme.onPrimary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.day,
    required this.selected,
    required this.onTap,
  });

  final int day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return FilterChip(
      label: Text(weekdayShort(day)),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: true,
      selectedColor: scheme.primaryContainer,
      checkmarkColor: scheme.onPrimaryContainer,
      backgroundColor: scheme.surfaceContainerHigh,
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide(
        color: selected ? scheme.primary : scheme.outlineVariant,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
