import 'package:flutter/material.dart';

import '../models/note.dart';

Future<bool> showDeleteNoteDialog(BuildContext context, Note note) async {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;

  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
        title: const Text('حذف الملاحظة؟'),
        content: Text(
          'سيتم حذف «${note.title}» من مفكرتك. يمكنك التراجع فورًا بعد الحذف.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('الاحتفاظ بها'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            child: const Text('حذف'),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
