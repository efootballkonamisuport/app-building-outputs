import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/day_counter.dart';

Future<bool> showDeleteCounterDialog(
  BuildContext context,
  DayCounter counter,
) async {
  final l10n = L10n.of(context);
  final scheme = Theme.of(context).colorScheme;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
        title: Text(l10n.deleteConfirmTitle),
        content: Text(l10n.deleteConfirmBody(counter.title)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
              minimumSize: const Size(64, 44),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}
