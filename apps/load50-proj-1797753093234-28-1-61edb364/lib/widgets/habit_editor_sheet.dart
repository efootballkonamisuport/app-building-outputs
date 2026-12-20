import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store_scope.dart';

Future<void> showHabitEditorSheet(BuildContext context, {Habit? habit}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) => HabitEditorSheet(habit: habit),
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late IconData _icon;
  late DayPart _part;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final Habit? habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _icon = habit?.icon ?? habitIconOptions.first.icon;
    _part = habit?.part ?? _defaultPartForNow();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  DayPart _defaultPartForNow() {
    final int hour = DateTime.now().hour;
    if (hour < 12) {
      return DayPart.morning;
    }
    if (hour < 17) {
      return DayPart.afternoon;
    }
    return DayPart.evening;
  }

  void _submit() {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    final store = HabitStoreScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final String name = _nameController.text.trim();
    final bool editing = _isEditing;

    if (editing) {
      store.updateHabit(
        widget.habit!.copyWith(name: name, icon: _icon, part: _part),
      );
    } else {
      store.addHabit(name: name, icon: _icon, part: _part);
    }

    HapticFeedback.mediumImpact();
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(editing ? 'Habit updated' : 'Habit added')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final store = HabitStoreScope.of(context);
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final double safeBottom = MediaQuery.viewPaddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.86,
        minChildSize: 0.6,
        maxChildSize: 0.94,
        snap: true,
        snapSizes: const <double>[0.86, 0.94],
        builder: (BuildContext context, ScrollController scrollController) {
          return Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Semantics(
                                  header: true,
                                  child: Text(
                                    _isEditing ? 'Edit habit' : 'New habit',
                                    style: textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _isEditing
                                      ? 'Update the name, icon, or time of day.'
                                      : 'Keep it small and specific so it is easy to repeat.',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Close',
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        key: const Key('habit-name-field'),
                        controller: _nameController,
                        autofocus: !_isEditing,
                        maxLength: 40,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: const InputDecoration(
                          labelText: 'Habit name',
                          hintText: 'e.g. Drink a glass of water',
                          prefixIcon: Icon(Icons.edit_outlined),
                        ),
                        validator: (String? value) {
                          final String name = value?.trim() ?? '';
                          if (name.isEmpty) {
                            return 'Give your habit a short name.';
                          }
                          final String lower = name.toLowerCase();
                          final bool duplicate = store.habits.any(
                            (Habit item) =>
                                item.id != widget.habit?.id &&
                                item.name.toLowerCase() == lower,
                          );
                          if (duplicate) {
                            return 'That habit is already on your list.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      Semantics(
                        header: true,
                        child: Text(
                          'Choose an icon',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          for (final HabitIconOption option in habitIconOptions)
                            _ChoicePill(
                              icon: option.icon,
                              label: option.label,
                              selected: _icon == option.icon,
                              onTap: () => setState(() => _icon = option.icon),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Semantics(
                        header: true,
                        child: Text(
                          'When will you do it?',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          for (final DayPart part in DayPart.values)
                            _ChoicePill(
                              icon: part.icon,
                              label: part.label,
                              selected: _part == part,
                              onTap: () => setState(() => _part = part),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    border: Border(
                      top: BorderSide(
                        color: scheme.outlineVariant.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + safeBottom),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _submit,
                            icon: const Icon(Icons.check_rounded),
                            label: Text(
                              _isEditing ? 'Save changes' : 'Add habit',
                            ),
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
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color foreground =
        selected ? scheme.onSecondaryContainer : scheme.onSurface;

    return ChoiceChip(
      selected: selected,
      showCheckmark: true,
      checkmarkColor: scheme.onSecondaryContainer,
      avatar: selected ? null : Icon(icon, size: 18, color: foreground),
      label: Text(label),
      labelStyle: textTheme.labelLarge?.copyWith(
        color: foreground,
        fontWeight: FontWeight.w700,
      ),
      selectedColor: scheme.secondaryContainer,
      backgroundColor: scheme.surfaceContainerHigh,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      onSelected: (_) {
        HapticFeedback.selectionClick();
        onTap();
      },
    );
  }
}
