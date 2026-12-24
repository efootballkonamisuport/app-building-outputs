import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../widgets/cards.dart';
import '../widgets/shelf_picker.dart';
import 'book_detail_screen.dart';

class ShelvesScreen extends StatelessWidget {
  const ShelvesScreen({
    super.key,
    required this.onBrowseLibrary,
  });

  final VoidCallback onBrowseLibrary;

  Future<void> _createShelf(BuildContext context) async {
    final name = await promptShelfName(
      context,
      title: 'رف جديد',
      confirmLabel: 'إنشاء الرف',
    );
    if (name == null || !context.mounted) return;
    final state = LibraryScope.read(context);
    final shelf = state.createShelf(name);
    if (shelf == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('أُنشئ رف «${shelf.name}». أضف إليه كتبك من صفحة أي كتاب.'),
        ),
      );
  }

  void _openBook(BuildContext context, Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BookDetailScreen(book: book)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = LibraryScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final favorites = state.favoriteBooks;
    final completed = state.completedBooks;
    final shelves = state.shelves;

    return Scaffold(
      appBar: AppBar(title: const Text('رفوفي')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.favorite_rounded,
                    value: '${favorites.length}',
                    label: 'كتب مفضلة',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    icon: Icons.workspace_premium_rounded,
                    value: '${completed.length}',
                    label: 'كتب أتممتها',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    icon: Icons.collections_bookmark_rounded,
                    value: '${shelves.length}',
                    label: 'رفوف خاصة',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(
            title: 'المفضلة',
            subtitle: 'الكتب التي تحب أن تعود إليها',
          ),
          if (favorites.isEmpty)
            EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'لا كتب في المفضلة بعد',
              message: 'اضغط على القلب في أي كتاب أو أثناء القراءة ليظهر هنا.',
              actionLabel: 'تصفح المكتبة',
              onAction: onBrowseLibrary,
              tonalAction: true,
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < favorites.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        left: i == favorites.length - 1 ? 0 : 14,
                      ),
                      child: BookCard(
                        book: favorites[i],
                        width: 112,
                        onTap: () => _openBook(context, favorites[i]),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'رفوفي الخاصة',
            subtitle: shelves.isEmpty
                ? 'نظّم مكتبتك في رفوف تناسب مزاجك'
                : '${shelves.length} رفوف تنظم بها مكتبتك',
          ),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _createShelf(context),
              icon: const Icon(Icons.create_new_folder_rounded),
              label: const Text('إنشاء رف جديد'),
            ),
          ),
          const SizedBox(height: 12),
          if (shelves.isEmpty)
            const EmptyState(
              icon: Icons.collections_bookmark_rounded,
              title: 'لا توجد رفوف خاصة بعد',
              message: 'أنشئ رفك الأول من الزر بالأعلى، ثم أضف إليه الكتب من صفحة أي كتاب.',
            )
          else
            for (final shelf in shelves)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ShelfCard(
                  shelf: shelf,
                  state: state,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ShelfDetailScreen(
                        shelfId: shelf.id,
                        onBrowseLibrary: onBrowseLibrary,
                      ),
                    ),
                  ),
                ),
              ),
          const SizedBox(height: 16),
          SectionHeader(
            title: 'كتب أتممتها',
            subtitle: completed.isEmpty
                ? null
                : '${completed.length} كتابًا وصلت إلى نهايته',
          ),
          if (completed.isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: scheme.primaryContainer.withValues(alpha: 0.5),
                    ),
                    child: Icon(Icons.emoji_events_rounded, color: scheme.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'عندما تُنهي قراءة كتاب سيظهر هنا، مع شاشة احتفال صغيرة وتقدّم محفوظ في رفوفك.',
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.7),
                    ),
                  ),
                ],
              ),
            )
          else
            for (final book in completed)
              BookListTile(
                book: book,
                onTap: () => _openBook(context, book),
              ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: scheme.primary, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _ShelfCard extends StatelessWidget {
  const _ShelfCard({
    required this.shelf,
    required this.state,
    required this.onTap,
  });

  final Shelf shelf;
  final LibraryState state;
  final VoidCallback onTap;

  Future<void> _rename(BuildContext context) async {
    final name = await promptShelfName(
      context,
      title: 'إعادة تسمية الرف',
      initialName: shelf.name,
      confirmLabel: 'حفظ',
    );
    if (name != null) state.renameShelf(shelf.id, name);
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الرف؟'),
        content: Text(
          'سيُزال الرف «${shelf.name}» فقط، وتبقى كتبه في مكتبتك.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed == true) state.deleteShelf(shelf.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final count = shelf.bookIds.length;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(shelf.icon, color: scheme.primary, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shelf.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      count == 0
                          ? 'رف فارغ • أضف كتبًا من صفحة الكتاب'
                          : '$count ${count == 1 ? 'كتاب' : 'كتب'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: count == 0 ? scheme.onSurfaceVariant : scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'خيارات الرف',
                icon: Icon(Icons.more_vert_rounded, color: scheme.onSurfaceVariant),
                onSelected: (value) {
                  if (value == 'rename') _rename(context);
                  if (value == 'delete') _delete(context);
                },
                itemBuilder: (context) => const [
                  PopupMenuItem<String>(
                    value: 'rename',
                    child: Row(
                      children: [
                        Icon(Icons.drive_file_rename_outline_rounded, size: 20),
                        SizedBox(width: 8),
                        Text('إعادة تسمية'),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded, size: 20),
                        SizedBox(width: 8),
                        Text('حذف الرف'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ShelfDetailScreen extends StatelessWidget {
  const ShelfDetailScreen({
    super.key,
    required this.shelfId,
    required this.onBrowseLibrary,
  });

  final String shelfId;
  final VoidCallback onBrowseLibrary;

  Future<void> _rename(BuildContext context, Shelf shelf) async {
    final state = LibraryScope.read(context);
    final name = await promptShelfName(
      context,
      title: 'إعادة تسمية الرف',
      initialName: shelf.name,
      confirmLabel: 'حفظ',
    );
    if (name != null) state.renameShelf(shelf.id, name);
  }

  Future<void> _delete(BuildContext context, Shelf shelf) async {
    final state = LibraryScope.read(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الرف؟'),
        content: Text('سيُزال الرف «${shelf.name}» فقط، وتبقى كتبه في مكتبتك.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      state.deleteShelf(shelf.id);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = LibraryScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shelf = state.shelfById(shelfId);

    if (shelf == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('الرف')),
        body: Center(
          child: Text('هذا الرف لم يعد موجودًا', style: theme.textTheme.bodyLarge),
        ),
      );
    }

    final books = <Book>[];
    for (final id in shelf.bookIds) {
      final book = state.bookById(id);
      if (book != null) books.add(book);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(shelf.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'خيارات الرف',
            onSelected: (value) {
              if (value == 'rename') _rename(context, shelf);
              if (value == 'delete') _delete(context, shelf);
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'rename',
                child: Row(
                  children: [
                    Icon(Icons.drive_file_rename_outline_rounded, size: 20),
                    SizedBox(width: 8),
                    Text('إعادة تسمية'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded, size: 20),
                    SizedBox(width: 8),
                    Text('حذف الرف'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: books.isEmpty
          ? ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
              children: [
                EmptyState(
                  icon: Icons.bookmark_border_rounded,
                  title: 'هذا الرف فارغ',
                  message:
                      'أضف كتبًا من صفحة أي كتاب عبر زر «أضف إلى رف»، أو تصفح المكتبة لاختيار كتابك الأول.',
                  actionLabel: 'تصفح المكتبة',
                  onAction: () {
                    Navigator.of(context).pop();
                    onBrowseLibrary();
                  },
                  tonalAction: true,
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Icon(shelf.icon, size: 16, color: scheme.primary),
                      const SizedBox(width: 6),
                      Text(
                        '${books.length} ${books.length == 1 ? 'كتاب' : 'كتب'} في هذا الرف',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                for (final book in books)
                  BookListTile(
                    book: book,
                    showChevron: false,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BookDetailScreen(book: book),
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: 'إزالة من الرف',
                      onPressed: () {
                        state.removeFromShelf(shelf.id, book.id);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text('أُزيل «${book.title}» من الرف'),
                            ),
                          );
                      },
                      icon: Icon(
                        Icons.remove_circle_outline_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
