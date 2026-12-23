import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'models.dart';
import 'theme.dart';

class AppScope extends InheritedNotifier<ReflectionState> {
  const AppScope({
    super.key,
    required ReflectionState super.notifier,
    required super.child,
  });

  static ReflectionState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this context.');
    return scope!.notifier!;
  }

  static ReflectionState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this context.');
    return scope!.notifier!;
  }
}

Future<T?> showDetentSheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext context, ScrollController controller)
  builder,
  double initialSize = 0.86,
  double minSize = 0.5,
  double maxSize = 0.95,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.scheme.surfaceContainerLow,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: initialSize,
          minChildSize: minSize,
          maxChildSize: maxSize,
          snap: true,
          snapSizes: [initialSize, maxSize],
          builder: (context, scrollController) {
            return builder(context, scrollController);
          },
        ),
      );
    },
  );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final scheme = context.scheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title,
            style: texts.titleLarge?.copyWith(color: scheme.onSurface),
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    );
  }
}

class EntryCard extends StatelessWidget {
  const EntryCard({
    super.key,
    required this.entry,
    this.maxLines,
    this.onDelete,
  });

  final JournalEntry entry;
  final int? maxLines;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final texts = context.texts;
    final tone = context.moodColors(entry.mood);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: tone.container,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    entry.mood.icon,
                    color: tone.onContainer,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.mood.label,
                        style: texts.titleSmall?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatEntryDate(entry.createdAt),
                        style: texts.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onDelete != null)
                  IconButton(
                    onPressed: onDelete,
                    tooltip: 'حذف الخاطرة',
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            if (entry.source != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: tone.container,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 2,
                  children: [
                    Icon(
                      Icons.explore_rounded,
                      size: 16,
                      color: tone.onContainer,
                    ),
                    Text(
                      entry.source!,
                      style: texts.labelSmall?.copyWith(
                        color: tone.onContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              entry.text,
              style: texts.bodyMedium?.copyWith(
                color: scheme.onSurface,
                height: 1.7,
              ),
              maxLines: maxLines,
              overflow: maxLines == null
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final texts = context.texts;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 36, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: texts.titleLarge?.copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: texts.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.edit_rounded),
            label: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}

class MoodOptionChip extends StatelessWidget {
  const MoodOptionChip({
    super.key,
    required this.mood,
    required this.selected,
    required this.onSelected,
  });

  final Mood mood;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final texts = context.texts;
    final tone = context.moodColors(mood);
    return ChoiceChip(
      selected: selected,
      showCheckmark: true,
      onSelected: (_) => onSelected(),
      avatar: selected
          ? null
          : Icon(mood.icon, size: 18, color: scheme.onSurfaceVariant),
      selectedColor: tone.container,
      backgroundColor: scheme.surfaceContainerLow,
      checkmarkColor: tone.onContainer,
      side: BorderSide(
        color: selected
            ? tone.accent.withValues(alpha: 0.45)
            : scheme.outlineVariant,
      ),
      label: Text(mood.label),
      labelStyle: texts.labelLarge?.copyWith(
        color: selected ? tone.onContainer : scheme.onSurface,
        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}

Future<EntryDraft?> showEntrySheet(
  BuildContext context, {
  required String title,
  required String hint,
  required Mood initialMood,
}) {
  return showDetentSheet<EntryDraft>(
    context,
    initialSize: 0.9,
    minSize: 0.55,
    maxSize: 0.96,
    builder: (sheetContext, scrollController) {
      return _EntryEditor(
        title: title,
        hint: hint,
        initialMood: initialMood,
        scrollController: scrollController,
      );
    },
  );
}

Future<void> composeEntry(
  BuildContext context,
  ReflectionState state, {
  String title = 'خاطرة جديدة',
  String? prompt,
  Mood? initialMood,
}) async {
  final draft = await showEntrySheet(
    context,
    title: title,
    hint: prompt ?? 'اكتب ما يشغل قلبك، بلا ترتيب ولا حكم...',
    initialMood: initialMood ?? state.checkInMood ?? Mood.calm,
  );
  if (draft == null || !context.mounted) {
    return;
  }
  state.addEntry(text: draft.text, mood: draft.mood);
  HapticFeedback.mediumImpact();
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    const SnackBar(content: Text('حُفظت خاطرتك في يومياتك.')),
  );
}

class _EntryEditor extends StatefulWidget {
  const _EntryEditor({
    required this.title,
    required this.hint,
    required this.initialMood,
    required this.scrollController,
  });

  final String title;
  final String hint;
  final Mood initialMood;
  final ScrollController scrollController;

  @override
  State<_EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends State<_EntryEditor> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  late Mood _mood;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _mood = widget.initialMood;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectMood(Mood mood) {
    if (_mood == mood) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _mood = mood;
    });
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      HapticFeedback.selectionClick();
      return;
    }
    Navigator.of(context)
        .pop(EntryDraft(text: _controller.text.trim(), mood: _mood));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final texts = context.texts;
    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.title,
                style: texts.headlineSmall?.copyWith(color: scheme.onSurface),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              tooltip: 'إغلاق',
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          'اكتب بحرية، بلا ترتيب ولا حكم.',
          style: texts.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        Text(
          'كيف تشعر الآن؟',
          style: texts.titleSmall?.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final mood in Mood.values)
              MoodOptionChip(
                mood: mood,
                selected: mood == _mood,
                onSelected: () => _selectMood(mood),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Form(
          key: _formKey,
          child: TextFormField(
            controller: _controller,
            minLines: 5,
            maxLines: 8,
            maxLength: 700,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            textDirection: TextDirection.rtl,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            style: texts.bodyLarge?.copyWith(color: scheme.onSurface),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintMaxLines: 5,
              alignLabelWithHint: true,
              counterText: '',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'اكتب كلمة واحدة على الأقل قبل الحفظ.';
              }
              return null;
            },
          ),
        ),
        const SizedBox(height: 6),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                '${toArabicDigits(value.text.runes.length)} / ${toArabicDigits(700)} حرف',
                style: texts.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.check_rounded),
            label: const Text('احفظ الخاطرة'),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'تبقى خواطرك في هذه الجلسة فقط.',
          textAlign: TextAlign.center,
          style: texts.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

Future<void> showAboutAppSheet(BuildContext context) {
  return showDetentSheet<void>(
    context,
    initialSize: 0.68,
    minSize: 0.45,
    maxSize: 0.88,
    builder: (sheetContext, scrollController) {
      final scheme = sheetContext.scheme;
      final texts = sheetContext.texts;
      return ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: [
          Center(
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.spa_rounded,
                size: 38,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'تأمل',
            textAlign: TextAlign.center,
            style: texts.headlineMedium?.copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: 8),
          Text(
            'رفيق هادئ ليومياتك، يرافقك في الأوقات الصعبة والخذلان دون أن يحكم عليك.',
            textAlign: TextAlign.center,
            style: texts.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          const _AboutPoint(
            icon: Icons.edit_note_rounded,
            text: 'يوميات قصيرة تساعدك على تسمية ما تشعر به.',
          ),
          const _AboutPoint(
            icon: Icons.explore_rounded,
            text: 'بوصلة تعامل ترشدك حسب طريقة معاملة الناس لك.',
          ),
          const _AboutPoint(
            icon: Icons.air_rounded,
            text: 'جلسة تنفّس من ثلاث أنفاس تعيدك إلى هدوئك.',
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'ما تكتبه يبقى في هذه الجلسة فقط، ويختفي عند إغلاق التطبيق.',
                    style: texts.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => Navigator.of(sheetContext).pop(),
              child: const Text('حسناً'),
            ),
          ),
        ],
      );
    },
  );
}

class _AboutPoint extends StatelessWidget {
  const _AboutPoint({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final texts = context.texts;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: scheme.onSecondaryContainer),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                text,
                style: texts.bodyMedium?.copyWith(color: scheme.onSurface),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
