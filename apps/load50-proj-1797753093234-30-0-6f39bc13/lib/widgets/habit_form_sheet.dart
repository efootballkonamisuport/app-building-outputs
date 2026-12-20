import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker_controller.dart';
import '../theme/tone_colors.dart';

/// Add or edit a habit in a snap-detent bottom sheet.
class HabitFormSheet extends StatefulWidget {
  const HabitFormSheet({
    super.key,
    required this.controller,
    this.existing,
  });

  final HabitTrackerController controller;
  final Habit? existing;

  @override
  State<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<HabitFormSheet> {
  late final TextEditingController _nameController;
  final FocusNode _nameFocusNode = FocusNode();
  ScrollController? _scrollController;
  late IconData _selectedIcon;
  late DayPart _selectedDayPart;
  late int _selectedTone;
  String? _nameError;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final Habit? existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _selectedIcon = existing?.icon ?? habitIconOptions.first.icon;
    _selectedDayPart = existing?.dayPart ?? DayPart.morning;
    _selectedTone = existing?.tone ?? 0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _nameController.text.trim();
    String? error;
    if (name.isEmpty) {
      error = 'Give this habit a short name.';
    } else if (name.length > 36) {
      error = 'Keep the name to 36 characters or fewer.';
    } else if (widget.controller.nameExists(
      name,
      excludingId: widget.existing?.id,
    )) {
      error = 'You already have a habit with this name.';
    }

    if (error != null) {
      setState(() => _nameError = error);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        final ScrollController? scrollController = _scrollController;
        if (scrollController != null && scrollController.hasClients) {
          scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
          );
        }
        _nameFocusNode.requestFocus();
      });
      return;
    }

    HapticFeedback.mediumImpact();
    if (_isEditing) {
      widget.controller.updateHabit(
        id: widget.existing!.id,
        name: name,
        icon: _selectedIcon,
        dayPart: _selectedDayPart,
        tone: _selectedTone,
      );
    } else {
      widget.controller.addHabit(
        name: name,
        icon: _selectedIcon,
        dayPart: _selectedDayPart,
        tone: _selectedTone,
      );
    }
    Navigator.of(context).pop(true);
  }

  void _selectIcon(IconData icon) {
    if (icon == _selectedIcon) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _selectedIcon = icon);
  }

  void _selectDayPart(DayPart part) {
    if (part == _selectedDayPart) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _selectedDayPart = part);
  }

  void _selectTone(int tone) {
    if (tone == _selectedTone) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _selectedTone = tone);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final bool isEditing = _isEditing;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.88,
      minChildSize: 0.6,
      maxChildSize: 0.96,
      snap: true,
      snapSizes: const <double>[0.88, 0.96],
      builder: (BuildContext context, ScrollController scrollController) {
        _scrollController = scrollController;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                24 + keyboardInset,
              ),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        isEditing ? Icons.edit_rounded : Icons.add_task_rounded,
                        size: 26,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Semantics(
                            header: true,
                            child: Text(
                              isEditing ? 'Edit habit' : 'New habit',
                              style: text.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isEditing
                                ? 'Fine-tune the details of this routine.'
                                : 'What small win will you repeat each day?',
                            style: text.bodyMedium?.copyWith(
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
                  key: const Key('habit-name-field'),
                  controller: _nameController,
                  focusNode: _nameFocusNode,
                  autofocus: !isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  maxLength: 36,
                  onSubmitted: (_) => _submit(),
                  onChanged: (_) {
                    if (_nameError != null) {
                      setState(() => _nameError = null);
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Habit name',
                    hintText: 'e.g. Drink a glass of water',
                    errorText: _nameError,
                    prefixIcon: const Icon(Icons.edit_rounded),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose an icon',
                  style: text.titleMedium?.copyWith(color: scheme.onSurface),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: <Widget>[
                    for (final HabitIconOption option in habitIconOptions)
                      _IconChoice(
                        option: option,
                        selected: _selectedIcon == option.icon,
                        tone: _selectedTone,
                        onTap: () => _selectIcon(option.icon),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  'When will you check in?',
                  style: text.titleMedium?.copyWith(color: scheme.onSurface),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final DayPart part in DayPart.values)
                      ChoiceChip(
                        label: Text(part.label),
                        selected: _selectedDayPart == part,
                        onSelected: (_) => _selectDayPart(part),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  'Pick a tint',
                  style: text.titleMedium?.copyWith(color: scheme.onSurface),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: <Widget>[
                    for (int tone = 0; tone < ToneColors.count; tone++)
                      _TintChoice(
                        tone: tone,
                        selected: _selectedTone == tone,
                        onTap: () => _selectTone(tone),
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                OverflowBar(
                  alignment: MainAxisAlignment.end,
                  overflowAlignment: OverflowBarAlignment.end,
                  spacing: 12,
                  overflowSpacing: 8,
                  children: <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      key: const Key('habit-form-submit'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                      onPressed: _submit,
                      child: Text(isEditing ? 'Save changes' : 'Add habit'),
                    ),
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

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.option,
    required this.selected,
    required this.tone,
    required this.onTap,
  });

  final HabitIconOption option;
  final bool selected;
  final int tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: option.label,
      child: Semantics(
        button: true,
        selected: selected,
        label: '${option.label} icon',
        onTap: onTap,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: selected
                  ? ToneColors.container(scheme, tone)
                  : scheme.surfaceContainerHighest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? scheme.primary
                    : scheme.outlineVariant.withValues(alpha: 0.65),
                width: selected ? 2 : 1,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: <Widget>[
                Icon(
                  option.icon,
                  size: 24,
                  color: selected
                      ? ToneColors.onContainer(scheme, tone)
                      : scheme.onSurfaceVariant,
                ),
                if (selected)
                  Positioned(
                    top: -5,
                    right: -5,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.check_rounded,
                        size: 12,
                        color: scheme.onPrimary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TintChoice extends StatelessWidget {
  const _TintChoice({
    required this.tone,
    required this.selected,
    required this.onTap,
  });

  final int tone;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String label = ToneColors.label(tone);
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: '$label tint',
        onTap: onTap,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? scheme.onSurface
                    : scheme.outlineVariant.withValues(alpha: 0.75),
                width: selected ? 2.5 : 1,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ToneColors.container(scheme, tone),
              ),
              alignment: Alignment.center,
              child: selected
                  ? Icon(
                      Icons.check_rounded,
                      size: 22,
                      color: ToneColors.onContainer(scheme, tone),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
