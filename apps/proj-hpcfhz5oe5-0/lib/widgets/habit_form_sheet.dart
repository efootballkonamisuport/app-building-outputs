import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import 'common.dart';

class HabitFormResult {
  const HabitFormResult.saved(this.name) : deleted = false;
  const HabitFormResult.deleted(this.name) : deleted = true;

  final String name;
  final bool deleted;
}

Future<void> openHabitForm(
  BuildContext context,
  HabitController controller, {
  Habit? habit,
}) async {
  if (habit == null && controller.hapticsEnabled) {
    HapticFeedback.mediumImpact();
  }
  final result = await showModalBottomSheet<HabitFormResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9,
          minChildSize: 0.6,
          maxChildSize: 0.95,
          snap: true,
          snapSizes: const <double>[0.9],
          builder: (context, scrollController) {
            return HabitFormSheet(
              controller: controller,
              habit: habit,
              scrollController: scrollController,
            );
          },
        ),
      );
    },
  );

  if (!context.mounted || result == null) {
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        result.deleted
            ? 'تم حذف «${result.name}»'
            : 'تم حفظ «${result.name}»',
      ),
    ),
  );
}

Future<void> deleteHabitFlow(
  BuildContext context,
  HabitController controller,
  Habit habit,
) async {
  final confirmed = await showDeleteHabitDialog(context, habit);
  if (confirmed != true || !context.mounted) {
    return;
  }
  if (controller.hapticsEnabled) {
    HapticFeedback.mediumImpact();
  }
  await controller.deleteHabit(habit.id);
  if (!context.mounted) {
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(content: Text('تم حذف «${habit.name}»')),
  );
}

Future<bool> showDeleteHabitDialog(BuildContext context, Habit habit) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final scheme = theme.colorScheme;
      return AlertDialog(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        icon: TonalIcon(
          icon: Icons.delete_outline_rounded,
          background: scheme.errorContainer,
          foreground: scheme.onErrorContainer,
          size: 56,
        ),
        title: Text(
          'حذف العادة؟',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
        ),
        content: Text(
          'سيتم حذف «${habit.name}» وسجل إنجازاتها نهائياً.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

class HabitFormSheet extends StatefulWidget {
  const HabitFormSheet({
    super.key,
    required this.controller,
    required this.scrollController,
    this.habit,
  });

  final HabitController controller;
  final ScrollController scrollController;
  final Habit? habit;

  @override
  State<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<HabitFormSheet> {
  late final TextEditingController _nameController;
  late int _iconIndex;
  late int _colorIndex;
  late HabitTimeSlot _timeSlot;
  late final Set<int> _days;
  bool _saving = false;

  bool get _isEditing => widget.habit != null;
  bool get _canSave => _nameController.text.trim().isNotEmpty && !_saving;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _nameController.addListener(_onNameChanged);
    _iconIndex = (habit?.iconIndex ?? 0).clamp(0, habitIconOptions.length - 1);
    _colorIndex = (habit?.colorIndex ?? 0).clamp(0, HabitPalette.length - 1);
    _timeSlot = habit?.timeSlot ?? HabitTimeSlot.morning;
    _days = <int>{...(habit?.days ?? const <int>[1, 2, 3, 4, 5, 6, 7])};
  }

  void _onNameChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _nameController.removeListener(_onNameChanged);
    _nameController.dispose();
    super.dispose();
  }

  void _selectFeedback() {
    if (widget.controller.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _save() async {
    if (!_canSave) {
      return;
    }
    FocusScope.of(context).unfocus();
    if (widget.controller.hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
    setState(() => _saving = true);
    final name = _nameController.text.trim();
    final habit = Habit(
      id: widget.habit?.id ?? widget.controller.newHabitId(),
      name: name,
      iconIndex: _iconIndex,
      colorIndex: _colorIndex,
      timeSlot: _timeSlot,
      days: _days.toList()..sort(),
      createdAt: widget.habit?.createdAt ?? widget.controller.today,
    );
    await widget.controller.saveHabit(habit);
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(HabitFormResult.saved(name));
  }

  Future<void> _delete() async {
    final habit = widget.habit;
    if (habit == null || _saving) {
      return;
    }
    final confirmed = await showDeleteHabitDialog(context, habit);
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _saving = true);
    await widget.controller.deleteHabit(habit.id);
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(HabitFormResult.deleted(habit.name));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final selectedIcon = habitIconOptions[_iconIndex];

    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            controller: widget.scrollController,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _isEditing ? 'تعديل العادة' : 'عادة جديدة',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'اجعلها بسيطة وواضحة لتسهيل الالتزام.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  TonalIcon(
                    icon: selectedIcon.icon,
                    background: HabitPalette.softBackground(_colorIndex, brightness),
                    foreground: HabitPalette.foreground(_colorIndex, brightness),
                    size: 54,
                    iconSize: 28,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _nameController,
                autofocus: !_isEditing,
                maxLength: 36,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) {
                  if (_canSave) {
                    _save();
                  }
                },
                style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurface),
                decoration: InputDecoration(
                  labelText: 'اسم العادة',
                  hintText: 'مثال: المشي 20 دقيقة',
                  counterText: '',
                  prefixIcon: Icon(Icons.edit_rounded, color: scheme.onSurfaceVariant),
                ),
              ),
              const SizedBox(height: 22),
              _FormLabel(text: 'اختر أيقونة'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (var index = 0; index < habitIconOptions.length; index++)
                    _IconChoice(
                      option: habitIconOptions[index],
                      selected: _iconIndex == index,
                      onTap: () {
                        _selectFeedback();
                        setState(() => _iconIndex = index);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 22),
              _FormLabel(text: 'اللون'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 2,
                runSpacing: 4,
                children: <Widget>[
                  for (var index = 0; index < HabitPalette.length; index++)
                    _ColorChoice(
                      index: index,
                      selected: _colorIndex == index,
                      onTap: () {
                        _selectFeedback();
                        setState(() => _colorIndex = index);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 22),
              _FormLabel(text: 'الوقت المفضل'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final slot in HabitTimeSlot.values)
                    _SelectChip(
                      label: slot.label,
                      icon: slot.icon,
                      selected: _timeSlot == slot,
                      onTap: () {
                        _selectFeedback();
                        setState(() => _timeSlot = slot);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                children: <Widget>[
                  Expanded(child: _FormLabel(text: 'أيام التكرار')),
                  Text(
                    'يوماً واحداً على الأقل',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 8,
                children: <Widget>[
                  for (final day in const <int>[
                    DateTime.saturday,
                    DateTime.sunday,
                    DateTime.monday,
                    DateTime.tuesday,
                    DateTime.wednesday,
                    DateTime.thursday,
                    DateTime.friday,
                  ])
                    _DayChoice(
                      day: day,
                      selected: _days.contains(day),
                      onTap: () {
                        final selected = _days.contains(day);
                        if (selected && _days.length == 1) {
                          _selectFeedback();
                          return;
                        }
                        _selectFeedback();
                        setState(() {
                          if (selected) {
                            _days.remove(day);
                          } else {
                            _days.add(day);
                          }
                        });
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(
              top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _canSave ? _save : null,
                      icon: Icon(_isEditing ? Icons.check_rounded : Icons.add_rounded),
                      label: Text(
                        _saving
                            ? 'جارٍ الحفظ...'
                            : (_isEditing ? 'حفظ التعديلات' : 'إضافة العادة'),
                      ),
                    ),
                  ),
                  if (_isEditing) ...<Widget>[
                    const SizedBox(height: 2),
                    TextButton.icon(
                      onPressed: _saving ? null : _delete,
                      style: TextButton.styleFrom(foregroundColor: scheme.error),
                      icon: const Icon(Icons.delete_outline_rounded, size: 20),
                      label: const Text('حذف العادة'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FormLabel extends StatelessWidget {
  const _FormLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.onSurface),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final HabitIconOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'أيقونة ${option.label}',
      child: Tooltip(
        message: option.label,
        excludeFromSemantics: true,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: selected ? scheme.primary : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? scheme.primary
                  : scheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Icon(
                option.icon,
                size: 24,
                color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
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
    required this.index,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final base = HabitPalette.base(index);
    return Semantics(
      button: true,
      selected: selected,
      label: 'لون ${HabitPalette.label(index)}',
      child: Tooltip(
        message: HabitPalette.label(index),
        excludeFromSemantics: true,
        child: InkResponse(
          onTap: onTap,
          radius: 24,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 38,
                height: 38,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? scheme.onSurface : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: base),
                  child: selected
                      ? const Center(
                          child: Icon(Icons.check_rounded, size: 18, color: Colors.white),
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

class _SelectChip extends StatelessWidget {
  const _SelectChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ChoiceChip(
      label: Text(label),
      avatar: Icon(
        icon,
        size: 17,
        color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
      ),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: scheme.primary,
      backgroundColor: scheme.surfaceContainerHigh,
      side: BorderSide(
        color: selected ? scheme.primary : scheme.outlineVariant.withValues(alpha: 0.5),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      labelStyle: theme.textTheme.labelMedium?.copyWith(
        color: selected ? scheme.onPrimary : scheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    );
  }
}

class _DayChoice extends StatelessWidget {
  const _DayChoice({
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
    return Semantics(
      label: weekdayName(day),
      child: FilterChip(
        label: Text(weekdayLetter(day)),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        selectedColor: scheme.primaryContainer,
        backgroundColor: scheme.surfaceContainerHigh,
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant.withValues(alpha: 0.5),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: theme.textTheme.labelLarge?.copyWith(
          color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}
