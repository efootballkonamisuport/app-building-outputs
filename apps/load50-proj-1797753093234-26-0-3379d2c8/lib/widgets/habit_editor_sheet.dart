import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';
import '../utils/dates.dart';

Future<void> showHabitEditor(
  BuildContext context,
  HabitTracker tracker, {
  Habit? habit,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.92,
        minChildSize: 0.62,
        maxChildSize: 0.94,
        snap: true,
        builder: (BuildContext context, ScrollController scrollController) {
          return HabitEditorSheet(
            tracker: tracker,
            habit: habit,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.tracker,
    required this.scrollController,
    this.habit,
  });

  final HabitTracker tracker;
  final ScrollController scrollController;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController;
  late String _emoji;
  late int _accentIndex;
  late Set<int> _weekdays;
  late DayPart _dayPart;
  String? _nameError;
  String? _daysError;
  bool _saved = false;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _emoji = habit?.emoji ?? habitEmojis.first;
    _accentIndex = habit?.accentIndex ?? 0;
    _weekdays = habit == null ? allWeekdays.toSet() : habit.weekdays.toSet();
    _dayPart = habit?.dayPart ?? _defaultDayPart();
  }

  DayPart _defaultDayPart() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return DayPart.morning;
    }
    if (hour < 17) {
      return DayPart.afternoon;
    }
    return DayPart.evening;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (_saved) {
      return;
    }
    final name = _nameController.text.trim();
    setState(() {
      _nameError = name.isEmpty ? 'Give this habit a short name.' : null;
      _daysError = _weekdays.isEmpty ? 'Pick at least one day.' : null;
    });
    if (_nameError != null || _daysError != null) {
      HapticFeedback.heavyImpact();
      return;
    }

    _saved = true;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final habit = widget.habit;
    if (habit != null) {
      widget.tracker.updateHabit(
        habit.copyWith(
          name: name,
          emoji: _emoji,
          accentIndex: _accentIndex,
          weekdays: _weekdays,
          dayPart: _dayPart,
        ),
      );
    } else {
      widget.tracker.addHabit(
        name: name,
        emoji: _emoji,
        accentIndex: _accentIndex,
        weekdays: _weekdays,
        dayPart: _dayPart,
      );
    }
    HapticFeedback.mediumImpact();
    navigator.pop();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(habit != null ? 'Habit updated' : '$name added'),
      ),
    );
  }

  void _toggleWeekday(int day) {
    setState(() {
      if (_weekdays.contains(day)) {
        _weekdays.remove(day);
      } else {
        _weekdays.add(day);
      }
      if (_weekdays.isNotEmpty) {
        _daysError = null;
      }
    });
  }

  void _applyPreset(Set<int> days) {
    setState(() {
      _weekdays = days.toSet();
      _daysError = null;
    });
  }

  bool _matchesPreset(Set<int> days) =>
      _weekdays.length == days.length && days.every(_weekdays.contains);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.surfaceContainerLow,
      child: ListView(
        controller: widget.scrollController,
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  _isEditing ? 'Edit habit' : 'New habit',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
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
          TextField(
            controller: _nameController,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Drink more water',
              errorText: _nameError,
            ),
            onChanged: (_) {
              if (_nameError != null) {
                setState(() => _nameError = null);
              }
            },
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 12),
          const _SectionLabel('Pick an icon'),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              children: <Widget>[
                for (var i = 0; i < habitEmojis.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _EmojiOption(
                      emoji: habitEmojis[i],
                      label: habitEmojiLabels[i],
                      selected: _emoji == habitEmojis[i],
                      onTap: () => setState(() => _emoji = habitEmojis[i]),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _SectionLabel('Accent color'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (var i = 0; i < habitAccents.length; i++)
                _ColorOption(
                  accent: habitAccents[i],
                  selected: _accentIndex == i,
                  onTap: () => setState(() => _accentIndex = i),
                ),
            ],
          ),
          const SizedBox(height: 20),
          const _SectionLabel('Time of day'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final part in DayPart.values)
                ChoiceChip(
                  avatar: Icon(
                    part.icon,
                    size: 18,
                    color: _dayPart == part
                        ? scheme.onSecondaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                  label: Text(part.label),
                  selected: _dayPart == part,
                  onSelected: (_) => setState(() => _dayPart = part),
                ),
            ],
          ),
          const SizedBox(height: 20),
          const _SectionLabel('Repeat on'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              ChoiceChip(
                label: const Text('Every day'),
                selected: _matchesPreset(allWeekdays),
                onSelected: (_) => _applyPreset(allWeekdays),
              ),
              ChoiceChip(
                label: const Text('Weekdays'),
                selected: _matchesPreset(weekdaySchedule),
                onSelected: (_) => _applyPreset(weekdaySchedule),
              ),
              ChoiceChip(
                label: const Text('Weekends'),
                selected: _matchesPreset(weekendSchedule),
                onSelected: (_) => _applyPreset(weekendSchedule),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              for (var day = DateTime.monday;
                  day <= DateTime.sunday;
                  day++) ...<Widget>[
                if (day > DateTime.monday) const SizedBox(width: 4),
                Expanded(
                  child: _DayToggle(
                    label: weekdayInitials[day]!,
                    semanticLabel: weekdayNames[day - 1],
                    selected: _weekdays.contains(day),
                    onTap: () => _toggleWeekday(day),
                  ),
                ),
              ],
            ],
          ),
          if (_daysError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 4),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.error_outline_rounded,
                    size: 16,
                    color: scheme.error,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _daysError!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _save,
                  child: Text(_isEditing ? 'Save' : 'Add habit'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmojiOption extends StatelessWidget {
  const _EmojiOption({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: 'Icon: $label',
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? scheme.primary : Colors.transparent,
                width: 2,
              ),
            ),
            child: Text(
              emoji,
              textScaler: TextScaler.noScaling,
              style: const TextStyle(fontSize: 24, height: 1),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorOption extends StatelessWidget {
  const _ColorOption({
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final HabitAccent accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onAccent =
        ThemeData.estimateBrightnessForColor(accent.seed) == Brightness.dark
            ? Colors.white
            : Colors.black;
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: '${accent.label} color',
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkResponse(
          onTap: onTap,
          radius: 26,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
                width: 46,
                height: 46,
                padding: const EdgeInsets.all(3.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? scheme.onSurface : Colors.transparent,
                    width: 2.5,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: accent.seed,
                    shape: BoxShape.circle,
                  ),
                  child: selected
                      ? Icon(Icons.check_rounded, size: 20, color: onAccent)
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

class _DayToggle extends StatelessWidget {
  const _DayToggle({
    required this.label,
    required this.semanticLabel,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: semanticLabel,
      onTap: onTap,
      child: Material(
        color: selected ? scheme.primary : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Center(
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
