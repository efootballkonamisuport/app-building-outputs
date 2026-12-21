import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'habit_tracker_state.dart';
import 'models.dart';

Future<void> showHabitEditor(
  BuildContext context,
  HabitTrackerState state, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => HabitEditorSheet(state: state, habit: habit),
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, required this.state, this.habit});

  final HabitTrackerState state;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late HabitIcon _icon;
  late HabitAccent _accent;
  late HabitSchedule _schedule;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _icon = habit?.icon ?? HabitIcon.water;
    _accent = habit?.accent ?? HabitAccent.teal;
    _schedule = habit?.schedule ?? HabitSchedule.daily;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    HapticFeedback.mediumImpact();
    final name = _nameController.text.trim();
    final existing = widget.habit;
    if (existing == null) {
      widget.state.addHabit(
        name: name,
        icon: _icon,
        accent: _accent,
        schedule: _schedule,
      );
    } else {
      widget.state.updateHabit(
        existing.copyWith(
          name: name,
          icon: _icon,
          accent: _accent,
          schedule: _schedule,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  Future<void> _confirmDelete() async {
    final habit = widget.habit;
    if (habit == null) return;
    final scheme = Theme.of(context).colorScheme;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: Text('Delete "${habit.name}"?'),
          content: const Text(
            'Its check-ins will be removed too. This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep habit'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (shouldDelete == true && mounted) {
      widget.state.deleteHabit(habit.id);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final media = MediaQuery.of(context);
    final bottomInset = media.viewInsets.bottom;
    final available = media.size.height - bottomInset - media.padding.top - 24;
    final upper = media.size.height * 0.92;
    final maxHeight = available < 180
        ? (available < 120 ? 120.0 : available)
        : available.clamp(180.0, upper).toDouble();

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isEditing ? 'Edit habit' : 'New habit',
                              style: theme.textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isEditing
                                  ? 'Adjust the details or schedule.'
                                  : 'Pick something small you can repeat each day.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                        tooltip: 'Close',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    maxLength: 40,
                    onFieldSubmitted: (_) => _save(),
                    decoration: const InputDecoration(
                      labelText: 'Habit name',
                      hintText: 'For example, stretch for five minutes',
                      prefixIcon: Icon(Icons.edit_rounded),
                    ),
                    validator: (value) {
                      final name = value?.trim() ?? '';
                      if (name.isEmpty) {
                        return 'Give your habit a short name.';
                      }
                      if (name.length > 40) {
                        return 'Keep the name under 40 characters.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  const _PickerLabel('Choose an icon'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in HabitIcon.values)
                        _IconChoice(
                          option: option,
                          accent: _accent,
                          selected: option == _icon,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _icon = option);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const _PickerLabel('Pick a color'),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final option in HabitAccent.values)
                        _ColorChoice(
                          accent: option,
                          selected: option == _accent,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _accent = option);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const _PickerLabel('Repeat'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in HabitSchedule.values)
                        ChoiceChip(
                          label: Text(option.label),
                          selected: _schedule == option,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _schedule = option);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _schedule.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _save,
                    icon: Icon(
                      _isEditing ? Icons.check_rounded : Icons.add_rounded,
                    ),
                    label: Text(_isEditing ? 'Save changes' : 'Add habit'),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                      if (_isEditing)
                        TextButton.icon(
                          onPressed: _confirmDelete,
                          style: TextButton.styleFrom(
                            foregroundColor: scheme.error,
                          ),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                          ),
                          label: const Text('Delete habit'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PickerLabel extends StatelessWidget {
  const _PickerLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(label, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.option,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final HabitIcon option;
  final HabitAccent accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accentColor = accent.colorFor(theme.brightness);
    final background = selected
        ? accent.containerFor(theme.brightness)
        : scheme.surfaceContainerHighest;

    return Semantics(
      button: true,
      selected: selected,
      label: '${option.label} icon',
      onTap: onTap,
      child: ExcludeSemantics(
        child: SizedBox(
          width: 54,
          height: 54,
          child: Material(
            color: background,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: selected ? accentColor : Colors.transparent,
                width: 2,
              ),
            ),
            child: InkWell(
              onTap: onTap,
              child: Icon(
                option.icon,
                size: 26,
                color: selected ? accentColor : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final HabitAccent accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;

    return Semantics(
      button: true,
      selected: selected,
      label: '${accent.label} color',
      onTap: onTap,
      child: ExcludeSemantics(
        child: SizedBox(
          width: 48,
          height: 48,
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  width: selected ? 36 : 32,
                  height: selected ? 36 : 32,
                  decoration: BoxDecoration(
                    color: accent.colorFor(brightness),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected
                          ? scheme.onSurface
                          : scheme.surfaceContainerLow,
                      width: selected ? 3 : 2,
                    ),
                  ),
                  child: selected
                      ? Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: accent.onColorFor(brightness),
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
