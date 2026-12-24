import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';

Future<String?> promptShelfName(
  BuildContext context, {
  String title = 'رف جديد',
  String initialName = '',
  String confirmLabel = 'إنشاء',
}) async {
  final controller = TextEditingController(text: initialName);
  String? error;

  final result = await showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          void submit() {
            final value = controller.text.trim();
            if (value.isEmpty) {
              setDialogState(() => error = 'اكتب اسمًا للرف');
              return;
            }
            Navigator.of(dialogContext).pop(value);
          }

          return AlertDialog(
            title: Text(title),
            content: TextField(
              controller: controller,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => submit(),
              decoration: InputDecoration(
                hintText: 'مثال: رف القراءة الهادئة',
                errorText: error,
                prefixIcon: const Icon(Icons.collections_bookmark_rounded),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: submit,
                child: Text(confirmLabel),
              ),
            ],
          );
        },
      );
    },
  );

  controller.dispose();
  return result;
}

/// Bottom sheet that lets the user toggle a book in their shelves.
Future<void> showShelfPicker(BuildContext context, Book book) {
  final state = LibraryScope.read(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      return ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final theme = Theme.of(context);
          final scheme = theme.colorScheme;
          return SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'أضف «${book.title}» إلى رف',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'اختر رفًا أو أنشئ رفًا جديدًا لهذا الكتاب',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                      children: [
                        if (state.shelves.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 10,
                            ),
                            child: Text(
                              'لا توجد رفوف خاصة بعد. أنشئ رفك الأول من الزر أدناه.',
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ),
                        for (final shelf in state.shelves)
                          CheckboxListTile(
                            value: shelf.bookIds.contains(book.id),
                            onChanged: (checked) {
                              if (checked == true) {
                                state.addToShelf(shelf.id, book.id);
                              } else {
                                state.removeFromShelf(shelf.id, book.id);
                              }
                            },
                            title: Text(
                              shelf.name,
                              style: theme.textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text('${shelf.bookIds.length} كتاب'),
                            secondary: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(shelf.icon, color: scheme.primary, size: 22),
                            ),
                            controlAffinity: ListTileControlAffinity.trailing,
                            activeColor: scheme.primary,
                            checkColor: scheme.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final name = await promptShelfName(
                            sheetContext,
                            title: 'رف جديد',
                            confirmLabel: 'أنشئ وأضف',
                          );
                          if (name != null) {
                            state.createShelf(name, firstBookId: book.id);
                          }
                        },
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('رف جديد بهذا الكتاب'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
