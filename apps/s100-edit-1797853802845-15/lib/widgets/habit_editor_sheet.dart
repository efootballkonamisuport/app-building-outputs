import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/tracker_scope.dart';
import '../theme/app_theme.dart';

Future<void> openHabitEditor(BuildContext context, {Habit? habit}) async {
  final model = TrackerScope.of(context);
  final draft = await showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    builder: (sheetContext) => HabitEditorSheet(habit: habit),
  );

  if (draft == null) {
    return;
  }

  if (habit == null) {
    model.addHabit(draft);
  } else {
    model.updateHabit(habit.id, draft);
  }
  HapticFeedback.mediumImpact();
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  static const _minuteChoices = <int>[5, 10, 15, 20, 30];

  late final TextEditingController _titleController;
  late IconData _selectedIcon;
  late int _toneIndex;
  late int _minutes;
  bool _showTitleError = false;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _titleController = TextEditingController(text: habit?.title ?? '');
    _selectedIcon = habit?.icon ?? habitIconChoices.first.icon;
    _toneIndex = habit?.toneIndex ?? 0;
    _minutes = habit?.minutes ?? 15;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _selectIcon(int index) {
    setState(() {
      _selectedIcon = habitIconChoices[index].icon;
      _toneIndex = index % 6;
    });
    HapticFeedback.selectionClick();
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _showTitleError = true);
      HapticFeedback.heavyImpact();
      return;
    }

    Navigator.of(context).pop(
      HabitDraft(
        title: title,
        icon: _selectedIcon,
        toneIndex: _toneIndex,
        minutes: _minutes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _isEditing ? 'Edit habit' : 'New habit',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _HabitPreview(
              title: _titleController.text.trim().isEmpty
                  ? 'Your new habit'
                  : _titleController.text.trim(),
              icon: _selectedIcon,
              toneIndex: _toneIndex,
              minutes: _minutes,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              onChanged: (_) {
                setState(() {
                  if (_showTitleError) {
                    _showTitleError = false;
                  }
                });
              },
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Take a 15 minute walk',
                counterText: '',
                errorText: _showTitleError ? 'Give this habit a name' : null,
                prefixIcon: const Icon(Icons.edit_note_rounded),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Minutes',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final minutes in _minuteChoices)
                  ChoiceChip(
                    label: Text('$minutes min'),
                    selected: _minutes == minutes,
                    showCheckmark: false,
                    onSelected: (_) {
                      setState(() => _minutes = minutes);
                      HapticFeedback.selectionClick();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Icon',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var index = 0; index < habitIconChoices.length; index++)
                  _IconOption(
                    choice: habitIconChoices[index],
                    selected: _selectedIcon == habitIconChoices[index].icon,
                    toneIndex: index % 6,
                    onTap: () => _selectIcon(index),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(_isEditing ? 'Save changes' : 'Add habit'),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                'Habits stay on this device for this session.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitPreview extends StatelessWidget {
  const _HabitPreview({
    required this.title,
    required this.icon,
    required this.toneIndex,
    required this.minutes,
  });

  final String title;
  final IconData icon;
  final int toneIndex;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = habitAccentColor(toneIndex, scheme);
    final container = habitContainerColor(toneIndex, scheme);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: container,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: accent, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$minutes minute reset',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IconOption extends StatelessWidget {
  const _IconOption({
    required this.choice,
    required this.selected,
    required this.toneIndex,
    required this.onTap,
  });

  final HabitIconChoice choice;
  final bool selected;
  final int toneIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = habitAccentColor(toneIndex, scheme);

    return Semantics(
      button: true,
      selected: selected,
      label: choice.label,
      child: Tooltip(
        message: choice.label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: selected
                  ? scheme.secondaryContainer
                  : scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(16),
              border: selected
                  ? Border.all(color: scheme.primary, width: 2)
                  : null,
            ),
            child: Icon(
              choice.icon,
              color: selected ? accent : scheme.onSurfaceVariant,
              size: 26,
            ),
          ),
        ),
      ),
    );
  }
}
