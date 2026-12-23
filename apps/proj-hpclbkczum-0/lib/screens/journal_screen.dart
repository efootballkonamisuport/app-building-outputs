import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  Future<bool> _confirmDelete(BuildContext context) async {
    final scheme = context.scheme;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: const Text('حذف الخاطرة؟'),
          content: const Text(
            'ستختفي هذه الخاطرة من يومياتك. يمكنك التراجع بعد الحذف.',
          ),
          actions: [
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

  Future<void> _deleteEntry(
    BuildContext context,
    ReflectionState state,
    JournalEntry entry,
  ) async {
    final confirmed = await _confirmDelete(context);
    if (!confirmed || !context.mounted) {
      return;
    }
    final removed = state.removeEntry(entry.id);
    if (removed == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 6),
        content: const Text('حُذفت الخاطرة.'),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () {
            state.restoreEntry(removed);
            HapticFeedback.selectionClick();
          },
        ),
      ),
    );
  }

  String _countLabel(int count) {
    if (count == 0) {
      return 'لا خواطر';
    }
    if (count == 1) {
      return 'خاطرة واحدة';
    }
    if (count == 2) {
      return 'خاطرتان';
    }
    if (count <= 10) {
      return '${toArabicDigits(count)} خواطر';
    }
    return '${toArabicDigits(count)} خاطرة';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = context.scheme;
    final texts = context.texts;
    final entries = state.entries;

    return CustomScrollView(
      key: const PageStorageKey<String>('journal-scroll'),
      slivers: [
        const SliverAppBar.medium(
          automaticallyImplyLeading: false,
          title: Text('يومياتي'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'دفتر قلبك',
                          style: texts.headlineSmall?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'كل خاطرة خطوة صغيرة نحو الوضوح.',
                          style: texts.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.menu_book_rounded,
                          size: 16,
                          color: scheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _countLabel(entries.length),
                          style: texts.labelMedium?.copyWith(
                            color: scheme.onSecondaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (entries.isEmpty)
                EmptyState(
                  icon: Icons.edit_note_rounded,
                  title: 'صفحتك الأولى بانتظارك',
                  message: 'اكتب ما تشعر به بصدق، ولو كانت جملة واحدة. هنا لا أحد يستعجلك.',
                  actionLabel: 'اكتب أول خاطرة',
                  onAction: () => composeEntry(context, state),
                )
              else ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => composeEntry(context, state),
                    icon: const Icon(Icons.edit_rounded),
                    label: const Text('خاطرة جديدة'),
                  ),
                ),
                const SizedBox(height: 20),
                for (final entry in entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: EntryCard(
                      key: ValueKey<String>(entry.id),
                      entry: entry,
                      onDelete: () => _deleteEntry(context, state, entry),
                    ),
                  ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}
