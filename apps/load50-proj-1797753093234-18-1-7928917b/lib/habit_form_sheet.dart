import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'habit_tracker_controller.dart';
import 'models.dart';

Future<bool?> showHabitFormSheet(
  BuildContext context, {
  required HabitTrackerController controller,
  Habit? habit,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    builder: (BuildContext sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        minChildSize: 0.55,
        maxChildSize: 0.95,
        snap: true,
        snapSizes: const <double>[0.9],
        builder: (
          BuildContext context,
          ScrollController scrollController,
        ) {
          return _HabitFormSheet(
            controller: controller,
            existing: habit,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

class _HabitFormSheet extends StatefulWidget {
  const _HabitFormSheet({
    required this.controller,
    required this.existing,
    required this.scrollController,
  });

  final HabitTrackerController controller;
  final Habit? existing;
  final ScrollController scrollController;

  @override
  State<_HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<_HabitFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _cueController;
  late HabitIcon _selectedIcon;

  @override
  void initState() {
    super.initState();
    final Habit? existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _cueController = TextEditingController(text: existing?.cue ?? '');
    _selectedIcon = existing?.icon ?? HabitIcon.stretch;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cueController.dispose();
    super.dispose();
  }

  void _save() {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final String name = _nameController.text.trim();
    final String cue = _cueController.text.trim();
    final Habit? existing = widget.existing;
    if (existing == null) {
      widget.controller.addHabit(
        name: name,
        cue: cue,
        icon: _selectedIcon,
      );
    } else {
      widget.controller.updateHabit(
        existing.id,
        name: name,
        cue: cue,
        icon: _selectedIcon,
      );
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isEditing = widget.existing != null;
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      controller: widget.scrollController,
      padding: EdgeInsets.fromLTRB(20, 10, 20, 24 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isEditing ? Icons.edit_rounded : Icons.add_task_rounded,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        isEditing ? 'Edit habit' : 'New habit',
                        style: textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isEditing
                            ? 'Adjust the details to keep it useful.'
                            : 'Small and specific is easier to repeat.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  icon: const Icon(Icons.close_rounded),
                  tooltip: 'Close',
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              maxLength: 36,
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for five minutes',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
              validator: (String? value) {
                final String trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) {
                  return 'Give your habit a short name.';
                }
                if (widget.controller.hasHabitNamed(
                  trimmed,
                  excludingId: widget.existing?.id,
                )) {
                  return 'That habit is already on your checklist.';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _cueController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 36,
              onFieldSubmitted: (_) => _save(),
              decoration: const InputDecoration(
                labelText: 'Daily cue (optional)',
                hintText: 'e.g. After breakfast',
                prefixIcon: Icon(Icons.lightbulb_outline_rounded),
                helperText: 'A time or place that reminds you to do it.',
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Choose an icon',
              style: textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final HabitIcon icon in HabitIcon.values)
                  ChoiceChip(
                    label: Text(icon.label),
                    avatar: Icon(icon.iconData, size: 18),
                    selected: _selectedIcon == icon,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedIcon = icon);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: Icon(
                isEditing ? Icons.save_rounded : Icons.check_rounded,
              ),
              label: Text(isEditing ? 'Save changes' : 'Add habit'),
            ),
            const SizedBox(height: 4),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
