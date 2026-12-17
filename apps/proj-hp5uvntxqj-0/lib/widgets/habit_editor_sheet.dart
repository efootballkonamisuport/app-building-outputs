import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';

Future<bool?> showHabitEditor(BuildContext context, {Habit? habit}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (BuildContext sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.92,
        minChildSize: 0.62,
        maxChildSize: 0.96,
        snap: true,
        snapSizes: const <double>[0.92, 0.96],
        builder: (BuildContext context, ScrollController scrollController) {
          final double keyboard = MediaQuery.viewInsetsOf(context).bottom;
          return Padding(
            padding: EdgeInsets.only(bottom: keyboard),
            child: HabitEditorSheet(
              habit: habit,
              scrollController: scrollController,
            ),
          );
        },
      );
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.scrollController,
    this.habit,
  });

  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  static const List<String> _emojis = <String>[
    '🎯',
    '💧',
    '📚',
    '🏃',
    '🧘',
    '✍️',
    '🥗',
    '🌙',
    '☀️',
    '🚭',
    '🎨',
    '💤',
  ];

  static const List<String> _colorNames = <String>[
    'أخضر مزرق',
    'بنفسجي',
    'عنبري',
    'أزرق',
    'وردي',
    'زيتوني',
  ];

  late final TextEditingController _titleController;
  late String _emoji;
  late int _colorValue;
  late Set<int> _weekdays;
  bool _titleError = false;
  bool _daysError = false;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final Habit? habit = widget.habit;
    _titleController = TextEditingController(text: habit?.title ?? '');
    _emoji = habit?.emoji ?? '🎯';
    _colorValue = habit?.colorValue ?? AppPalette.habitColors.first;
    _weekdays = habit == null
        ? <int>{1, 2, 3, 4, 5, 6, 7}
        : Set<int>.of(habit.weekdays);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _save() {
    final String title = _titleController.text.trim();
    final bool hasNoDays = _weekdays.isEmpty;
    setState(() {
      _titleError = title.isEmpty;
      _daysError = hasNoDays;
    });
    if (title.isEmpty || hasNoDays) {
      HapticFeedback.heavyImpact();
      return;
    }

    final store = HabitScope.of(context);
    if (_isEditing) {
      store.updateHabit(
        widget.habit!.copyWith(
          title: title,
          emoji: _emoji,
          colorValue: _colorValue,
          weekdays: Set<int>.of(_weekdays),
        ),
      );
    } else {
      store.addHabit(
        title: title,
        emoji: _emoji,
        colorValue: _colorValue,
        weekdays: _weekdays,
      );
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(true);
  }

  Future<void> _confirmDelete() async {
    final Habit? habit = widget.habit;
    if (habit == null) {
      return;
    }
    final store = HabitScope.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('حذف العادة؟'),
          content: Text(
            'سيختفي سجل «${habit.title}» نهائياً من إحصاءاتك.',
          ),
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
    if (confirmed != true || !mounted) {
      return;
    }
    store.deleteHabit(habit.id);
    HapticFeedback.mediumImpact();
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = Color(_colorValue);

    return Material(
      color: scheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          const SizedBox(height: 10),
          Container(
            width: 34,
            height: 4,
            decoration: BoxDecoration(
              color: scheme.outlineVariant,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 12, 4),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    _isEditing ? 'تعديل العادة' : 'عادة جديدة',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  tooltip: 'إغلاق',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: widget.scrollController,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _FieldLabel(label: 'اسم العادة'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _titleController,
                    textInputAction: TextInputAction.done,
                    maxLength: 40,
                    onChanged: (_) {
                      setState(() => _titleError = false);
                    },
                    decoration: InputDecoration(
                      hintText: 'مثل: المشي 20 دقيقة',
                      errorText: _titleError
                          ? 'اكتب اسماً واضحاً للعادة'
                          : null,
                      prefixIcon: Icon(
                        Icons.edit_outlined,
                        color: scheme.onSurfaceVariant,
                      ),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 18),
                  _FieldLabel(label: 'الرمز'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _emojis.map((String emoji) {
                      final bool selected = emoji == _emoji;
                      return Semantics(
                        button: true,
                        selected: selected,
                        label: 'رمز $emoji',
                        child: InkWell(
                          key: ValueKey<String>('emoji-$emoji'),
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _emoji = emoji);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected
                                  ? scheme.primaryContainer
                                  : scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? scheme.primary
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 23, height: 1),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  _FieldLabel(label: 'اللون'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: List<Widget>.generate(
                      AppPalette.habitColors.length,
                      (int index) {
                        final int value = AppPalette.habitColors[index];
                        final Color color = Color(value);
                        final bool selected = value == _colorValue;
                        return Semantics(
                          button: true,
                          selected: selected,
                          label: 'لون ${_colorNames[index]}',
                          child: InkWell(
                            key: ValueKey<int>(value),
                            borderRadius: BorderRadius.circular(24),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _colorValue = value);
                            },
                            child: SizedBox(
                              width: 48,
                              height: 48,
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
                                          ? scheme.onSurface
                                          : scheme.surface,
                                      width: selected ? 3 : 2,
                                    ),
                                    boxShadow: selected
                                        ? <BoxShadow>[
                                            BoxShadow(
                                              color: color.withValues(
                                                alpha: 0.28,
                                              ),
                                              blurRadius: 0,
                                              spreadRadius: 3,
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: selected
                                      ? Icon(
                                          Icons.check_rounded,
                                          size: 20,
                                          color: AppPalette.onAccent(color),
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                  _FieldLabel(label: 'أيام التكرار'),
                  const SizedBox(height: 2),
                  Text(
                    'اختر الأيام التي تريد الالتزام فيها',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: List<Widget>.generate(7, (int index) {
                      final int weekday = index + 1;
                      final bool selected = _weekdays.contains(weekday);
                      return Tooltip(
                        message: weekdayName(weekday),
                        child: SizedBox(
                          width: 44,
                          height: 48,
                          child: FilterChip(
                            label: Text(weekdayShortName(weekday)),
                            selected: selected,
                            showCheckmark: false,
                            labelPadding: EdgeInsets.zero,
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.padded,
                            selectedColor: scheme.primaryContainer,
                            side: BorderSide(
                              color: selected
                                  ? scheme.primary
                                  : scheme.outlineVariant,
                            ),
                            labelStyle: TextStyle(
                              color: selected
                                  ? scheme.onPrimaryContainer
                                  : scheme.onSurfaceVariant,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                            onSelected: (bool value) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                if (value) {
                                  _weekdays.add(weekday);
                                } else {
                                  _weekdays.remove(weekday);
                                }
                                if (_weekdays.isNotEmpty) {
                                  _daysError = false;
                                }
                              });
                            },
                          ),
                        ),
                      );
                    }),
                  ),
                  if (_daysError) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(
                      'اختر يوماً واحداً على الأقل',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Text(
                            _emoji,
                            style: const TextStyle(fontSize: 22, height: 1),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _titleController.text.trim().isEmpty
                                ? 'معاينة عادتك الجديدة'
                                : _titleController.text.trim(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('save-habit-button'),
                      onPressed: _save,
                      icon: Icon(
                        _isEditing
                            ? Icons.check_rounded
                            : Icons.add_rounded,
                      ),
                      label: Text(
                        _isEditing ? 'حفظ التعديلات' : 'إضافة العادة',
                      ),
                    ),
                  ),
                  if (_isEditing) ...<Widget>[
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton.icon(
                        onPressed: _confirmDelete,
                        style: TextButton.styleFrom(
                          foregroundColor: scheme.error,
                        ),
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('حذف العادة'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
