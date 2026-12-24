import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';

Future<Book?> showAddBookSheet(BuildContext context) {
  return showModalBottomSheet<Book>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => const _AddBookSheet(),
  );
}

class _AddBookSheet extends StatefulWidget {
  const _AddBookSheet();

  @override
  State<_AddBookSheet> createState() => _AddBookSheetState();
}

class _AddBookSheetState extends State<_AddBookSheet> {
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _textController = TextEditingController();

  String _category = 'روايات';
  String? _titleError;
  String? _textError;

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _descriptionController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    final text = _textController.text.trim();
    setState(() {
      _titleError = title.isEmpty ? 'اكتب عنوان الكتاب' : null;
      _textError = text.isEmpty ? 'ألصق نص الكتاب أو اكتبه هنا' : null;
    });
    if (title.isEmpty || text.isEmpty) return;

    final state = LibraryScope.read(context);
    final book = state.addBook(
      title: title,
      author: _authorController.text,
      category: _category,
      description: _descriptionController.text,
      text: text,
    );
    Navigator.of(context).pop(book);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = LibraryScope.read(context);
    final categories = <String>['روايات', ...state.categories]
        .toSet()
        .toList(growable: false);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.library_add_rounded,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'إضافة كتاب إلى المكتبة',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'سيظهر الكتاب فورًا في مكتبتك ويُحفظ للقراءة دون اتصال',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'عنوان الكتاب',
                  hintText: 'مثال: رواية لم تُنشر بعد',
                  errorText: _titleError,
                  prefixIcon: const Icon(Icons.menu_book_rounded),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _authorController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'المؤلف (اختياري)',
                  hintText: 'اسم الكاتب',
                  prefixIcon: Icon(Icons.edit_rounded),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'التصنيف',
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in categories)
                    ChoiceChip(
                      label: Text(category),
                      selected: _category == category,
                      onSelected: (_) => setState(() => _category = category),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _descriptionController,
                maxLines: 2,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'نبذة قصيرة (اختياري)',
                  hintText: 'عن ماذا يتحدث الكتاب؟',
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'نص الكتاب',
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'ضع عنوان كل فصل في سطر يبدأ بعلامة # (مثال: # الفصل الأول). وإن لم تضع عناوين فسيُعرض النص فصلًا واحدًا.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _textController,
                minLines: 6,
                maxLines: 10,
                keyboardType: TextInputType.multiline,
                textAlignVertical: TextAlignVertical.top,
                decoration: InputDecoration(
                  hintText: 'ألصق النص الكامل للكتاب هنا...',
                  errorText: _textError,
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.library_add_check_rounded),
                  label: const Text('أضف إلى المكتبة'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
