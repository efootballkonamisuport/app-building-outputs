import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../models/day_counter.dart';
import '../theme.dart';

Future<DayCounter?> showCounterEditorSheet({
  required BuildContext context,
  required String id,
  required CounterKind initialKind,
  DayCounter? existing,
}) {
  return showModalBottomSheet<DayCounter>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return CounterEditorSheet(
        id: id,
        initialKind: initialKind,
        existing: existing,
      );
    },
  );
}

class CounterEditorSheet extends StatefulWidget {
  const CounterEditorSheet({
    super.key,
    required this.id,
    required this.initialKind,
    this.existing,
  });

  final String id;
  final CounterKind initialKind;
  final DayCounter? existing;

  @override
  State<CounterEditorSheet> createState() => _CounterEditorSheetState();
}

class _CounterEditorSheetState extends State<CounterEditorSheet> {
  static const List<String> _personEmojis = <String>[
    '👤',
    '👩',
    '👨',
    '👶',
    '👵',
    '🐾',
    '💛',
    '🌷',
  ];

  static const List<String> _eventEmojis = <String>[
    '📅',
    '🎉',
    '🎓',
    '✈️',
    '🏡',
    '💍',
    '💼',
    '🏆',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  late CounterKind _kind;
  late CountingMode _mode;
  late String _emoji;
  late int _accent;
  late DateTime _anchorDate;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _noteController = TextEditingController(text: existing?.note ?? '');
    _kind = existing?.kind ?? widget.initialKind;
    _mode = existing?.mode ?? CountingMode.since;
    _emoji = existing?.emoji ?? _emojiBaseFor(_kind).first;
    _accent = existing?.accent ?? 0;
    _anchorDate = _sanitizeDate(
      existing?.anchorDate ?? dateOnly(DateTime.now()),
      _mode,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  List<String> _emojiBaseFor(CounterKind kind) {
    return kind == CounterKind.person ? _personEmojis : _eventEmojis;
  }

  List<String> _emojiOptions() {
    final base = _emojiBaseFor(_kind);
    if (base.contains(_emoji)) return base;
    return <String>[_emoji, ...base.take(base.length - 1)];
  }

  DateTime _sanitizeDate(DateTime value, CountingMode mode) {
    final today = dateOnly(DateTime.now());
    final date = dateOnly(value);
    if (mode == CountingMode.since && date.isAfter(today)) return today;
    if (mode == CountingMode.until && date.isBefore(today)) return today;
    return date;
  }

  void _setKind(CounterKind value) {
    if (value == _kind) return;
    HapticFeedback.selectionClick();
    setState(() {
      _kind = value;
      final base = _emojiBaseFor(value);
      if (!base.contains(_emoji)) {
        _emoji = base.first;
      }
    });
  }

  void _setMode(CountingMode value) {
    if (value == _mode) return;
    HapticFeedback.selectionClick();
    setState(() {
      _mode = value;
      _anchorDate = _sanitizeDate(_anchorDate, value);
    });
  }

  void _setEmoji(String value) {
    if (value == _emoji) return;
    HapticFeedback.selectionClick();
    setState(() => _emoji = value);
  }

  void _setAccent(int value) {
    if (value == _accent) return;
    HapticFeedback.selectionClick();
    setState(() => _accent = value);
  }

  Future<void> _pickDate() async {
    final l10n = L10n.of(context);
    final today = dateOnly(DateTime.now());
    final firstDate = _mode == CountingMode.since
        ? DateTime(1900, 1, 1)
        : today;
    final lastDate = _mode == CountingMode.since
        ? today
        : DateTime(2200, 12, 31);
    final picked = await showDatePicker(
      context: context,
      initialDate: _sanitizeDate(_anchorDate, _mode),
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: l10n.pickDate,
    );
    if (picked == null || !mounted) return;
    setState(() => _anchorDate = dateOnly(picked));
  }

  void _save() {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    final now = dateOnly(DateTime.now());
    final result = DayCounter(
      id: widget.existing?.id ?? widget.id,
      title: _titleController.text.trim(),
      note: _noteController.text.trim(),
      kind: _kind,
      mode: _mode,
      anchorDate: _sanitizeDate(_anchorDate, _mode),
      emoji: _emoji,
      accent: _accent,
      createdAt: widget.existing?.createdAt ?? now,
    );
    HapticFeedback.lightImpact();
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isEditing = widget.existing != null;
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final dateText = MaterialLocalizations.of(
      context,
    ).formatMediumDate(_anchorDate);
    final emojis = _emojiOptions();

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        isEditing
                            ? l10n.editCounter
                            : l10n.addCounterTitle,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.close,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _SectionLabel(l10n.typeLabel),
                const SizedBox(height: 8),
                SegmentedButton<CounterKind>(
                  segments: <ButtonSegment<CounterKind>>[
                    ButtonSegment<CounterKind>(
                      value: CounterKind.person,
                      label: Text(l10n.person),
                    ),
                    ButtonSegment<CounterKind>(
                      value: CounterKind.event,
                      label: Text(l10n.event),
                    ),
                  ],
                  selected: <CounterKind>{_kind},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) {
                    _setKind(selection.first);
                  },
                ),
                const SizedBox(height: 20),
                _SectionLabel(l10n.iconLabel),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final emoji in emojis)
                      _EmojiOption(
                        emoji: emoji,
                        selected: emoji == _emoji,
                        semanticLabel: '${l10n.iconLabel} $emoji',
                        onTap: () => _setEmoji(emoji),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.titleLabel,
                    hintText: l10n.titleHint,
                    prefixIcon: const Icon(Icons.edit_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.titleRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                _SectionLabel(l10n.countingLabel),
                const SizedBox(height: 8),
                SegmentedButton<CountingMode>(
                  segments: <ButtonSegment<CountingMode>>[
                    ButtonSegment<CountingMode>(
                      value: CountingMode.since,
                      label: Text(l10n.since),
                    ),
                    ButtonSegment<CountingMode>(
                      value: CountingMode.until,
                      label: Text(l10n.until),
                    ),
                  ],
                  selected: <CountingMode>{_mode},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) {
                    _setMode(selection.first);
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  _mode == CountingMode.since
                      ? l10n.sinceHint
                      : l10n.untilHint,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                _DateField(
                  label: _mode == CountingMode.since
                      ? l10n.startDate
                      : l10n.targetDate,
                  dateText: dateText,
                  semanticsLabel: '${l10n.dateLabel}: $dateText',
                  onTap: _pickDate,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _noteController,
                  minLines: 1,
                  maxLines: 2,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: l10n.noteLabel,
                    hintText: l10n.noteHint,
                    prefixIcon: const Icon(Icons.notes_rounded),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 20),
                _SectionLabel(l10n.colorLabel),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _AccentOption(
                        accent: 0,
                        label: l10n.accentOcean,
                        selected: _accent == 0,
                        onTap: () => _setAccent(0),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _AccentOption(
                        accent: 1,
                        label: l10n.accentRose,
                        selected: _accent == 1,
                        onTap: () => _setAccent(1),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _AccentOption(
                        accent: 2,
                        label: l10n.accentHoney,
                        selected: _accent == 2,
                        onTap: () => _setAccent(2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _save,
                  icon: Icon(
                    isEditing ? Icons.check_rounded : Icons.add_rounded,
                  ),
                  label: Text(
                    isEditing ? l10n.saveChanges : l10n.saveCounter,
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: scheme.onSurfaceVariant,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _EmojiOption extends StatelessWidget {
  const _EmojiOption({
    required this.emoji,
    required this.selected,
    required this.semanticLabel,
    required this.onTap,
  });

  final String emoji;
  final bool selected;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(14);
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      child: Material(
        color: selected
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? scheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Text(
                emoji,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(fontSize: 24, height: 1),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.dateText,
    required this.semanticsLabel,
    required this.onTap,
  });

  final String label;
  final String dateText;
  final String semanticsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(16);
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: Material(
        color: scheme.surfaceContainerHighest,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                Icon(Icons.calendar_month_rounded, color: scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        label,
                        style: textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateText,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.edit_calendar_outlined,
                  size: 22,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AccentOption extends StatelessWidget {
  const _AccentOption({
    required this.accent,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final int accent;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: CounterAccent.container(scheme, accent),
                  border: Border.all(
                    color: selected
                        ? CounterAccent.solid(scheme, accent)
                        : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: selected
                    ? Icon(
                        Icons.check_rounded,
                        color: CounterAccent.onContainer(scheme, accent),
                      )
                    : null,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.labelMedium?.copyWith(
                  color: selected
                      ? scheme.onSurface
                      : scheme.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
