import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/note.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../widgets/app_category_chip.dart';
import '../widgets/delete_note_dialog.dart';

sealed class EditorResult {
  const EditorResult();
}

class EditorSaved extends EditorResult {
  const EditorSaved(this.note);

  final Note note;
}

class EditorDeleted extends EditorResult {
  const EditorDeleted(this.note);

  final Note note;
}

class NoteEditorSheet extends StatefulWidget {
  const NoteEditorSheet({
    super.key,
    required this.categories,
    this.initialNote,
    this.initialCategoryId,
  });

  final List<NoteCategory> categories;
  final Note? initialNote;
  final String? initialCategoryId;

  @override
  State<NoteEditorSheet> createState() => _NoteEditorSheetState();
}

class _NoteEditorSheetState extends State<NoteEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late final FocusNode _titleFocus;
  late final FocusNode _bodyFocus;
  late final String _defaultCategoryId;
  late String _categoryId;
  String? _titleError;

  bool get _isEditing => widget.initialNote != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialNote;
    _titleController = TextEditingController(text: initial?.title ?? '');
    _bodyController = TextEditingController(text: initial?.body ?? '');
    _titleFocus = FocusNode();
    _bodyFocus = FocusNode();
    final requestedCategory = widget.initialCategoryId;
    _defaultCategoryId = requestedCategory != null &&
            widget.categories
                .any((category) => category.id == requestedCategory)
        ? requestedCategory
        : widget.categories.first.id;
    _categoryId = initial?.categoryId ?? _defaultCategoryId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _titleFocus.dispose();
    _bodyFocus.dispose();
    super.dispose();
  }

  bool get _isDirty {
    final initial = widget.initialNote;
    if (initial == null) {
      return _titleController.text.trim().isNotEmpty ||
          _bodyController.text.trim().isNotEmpty ||
          _categoryId != _defaultCategoryId;
    }
    return _titleController.text.trim() != initial.title ||
        _bodyController.text.trim() != initial.body ||
        _categoryId != initial.categoryId;
  }

  Future<void> _requestClose() async {
    FocusScope.of(context).unfocus();
    if (!_isDirty) {
      Navigator.of(context).pop();
      return;
    }

    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('تجاهل التغييرات؟'),
          content: const Text(
            'إذا أغلقت الآن ستفقد ما كتبته في هذه الملاحظة.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('متابعة الكتابة'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('تجاهل'),
            ),
          ],
        );
      },
    );

    if (discard == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  void _save() {
    final title = _titleController.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (title.isEmpty) {
      setState(() => _titleError = 'أضف عنوانًا واضحًا للملاحظة');
      _titleFocus.requestFocus();
      HapticFeedback.mediumImpact();
      return;
    }

    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final initial = widget.initialNote;
    final note = Note(
      id: initial?.id ?? 'note-${now.microsecondsSinceEpoch}',
      title: title,
      body: _bodyController.text.trim(),
      categoryId: _categoryId,
      pinned: initial?.pinned ?? false,
      createdAt: initial?.createdAt ?? now,
      updatedAt: now,
    );

    HapticFeedback.lightImpact();
    Navigator.of(context).pop(EditorSaved(note));
  }

  Future<void> _delete() async {
    final note = widget.initialNote;
    if (note == null) return;
    final confirmed = await showDeleteNoteDialog(context, note);
    if (confirmed && mounted) {
      HapticFeedback.mediumImpact();
      Navigator.of(context).pop(EditorDeleted(note));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final reduceMotion = AppMotion.reduced(context);
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return PopScope<EditorResult>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _requestClose();
      },
      child: AnimatedPadding(
        duration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: FractionallySizedBox(
          heightFactor: 0.94,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadii.sheet),
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.16),
                  blurRadius: 28,
                  offset: const Offset(0, -6),
                ),
              ],
            ),
            child: Material(
              color: scheme.surface,
              clipBehavior: Clip.antiAlias,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppRadii.sheet),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: <Widget>[
                    _buildHeader(context),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'العنوان',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _titleController,
                              focusNode: _titleFocus,
                              autofocus: !_isEditing,
                              maxLines: 2,
                              minLines: 1,
                              textInputAction: TextInputAction.next,
                              textCapitalization: TextCapitalization.sentences,
                              style: theme.textTheme.titleLarge,
                              onChanged: (_) {
                                if (_titleError != null) {
                                  setState(() => _titleError = null);
                                }
                              },
                              onSubmitted: (_) => _bodyFocus.requestFocus(),
                              decoration: InputDecoration(
                                hintText: 'ماذا ستذاكر اليوم؟',
                                errorText: _titleError,
                                errorMaxLines: 2,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'التصنيف',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                for (final category in widget.categories)
                                  AppCategoryChip(
                                    label: category.label,
                                    icon: category.icon,
                                    iconColor: category.colorFor(
                                      theme.brightness,
                                    ),
                                    selected: _categoryId == category.id,
                                    onTap: () {
                                      if (_categoryId != category.id) {
                                        setState(
                                            () => _categoryId = category.id);
                                      }
                                    },
                                  ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'المحتوى',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _bodyController,
                              focusNode: _bodyFocus,
                              minLines: 7,
                              maxLines: null,
                              keyboardType: TextInputType.multiline,
                              textInputAction: TextInputAction.newline,
                              textCapitalization: TextCapitalization.sentences,
                              style: theme.textTheme.bodyLarge,
                              decoration: const InputDecoration(
                                hintText:
                                    'اكتب الخلاصة، التعريف، أو الأسئلة المهمة…',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _buildBottomBar(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadii.medium),
            ),
            child: Icon(
              _isEditing ? Icons.edit_note_rounded : Icons.note_add_rounded,
              color: scheme.onPrimaryContainer,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _isEditing ? 'تعديل الملاحظة' : 'ملاحظة جديدة',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  _isEditing
                      ? 'حدّث أفكارك واحفظها للمراجعة'
                      : 'دوّن الخلاصة قبل أن تنساها',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _requestClose,
            tooltip: 'إغلاق',
            style: IconButton.styleFrom(
              backgroundColor: scheme.surfaceContainer,
              foregroundColor: scheme.onSurfaceVariant,
              shape: const CircleBorder(),
            ),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Row(
          children: <Widget>[
            if (_isEditing) ...<Widget>[
              OutlinedButton.icon(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('حذف'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: scheme.error,
                  side: BorderSide(
                    color: scheme.error.withValues(alpha: 0.45),
                  ),
                  minimumSize: const Size(64, 56),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(_isEditing ? 'حفظ' : 'حفظ الملاحظة'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  textStyle: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
