import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../widgets/cards.dart';
import 'book_detail_screen.dart';
import 'search_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, this.initialCategory});

  final String? initialCategory;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late String _category;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory ?? 'الكل';
  }

  @override
  void didUpdateWidget(covariant LibraryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategory != oldWidget.initialCategory) {
      _category = widget.initialCategory ?? 'الكل';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = LibraryScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final categories = <String>['الكل', ...state.categories];
    final selected = categories.contains(_category) ? _category : 'الكل';
    final books = selected == 'الكل'
        ? state.books
        : state.books.where((b) => b.category == selected).toList();

    int countFor(String category) => category == 'الكل'
        ? state.books.length
        : state.books.where((b) => b.category == category).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('المكتبة'),
        actions: [
          IconButton(
            tooltip: 'البحث في المكتبة',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
            ),
            icon: const Icon(Icons.search_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                for (var i = 0; i < categories.length; i++)
                  Padding(
                    padding: EdgeInsets.only(left: i == categories.length - 1 ? 0 : 8),
                    child: ChoiceChip(
                      label: Text(
                        '${categories[i]} (${countFor(categories[i])})',
                      ),
                      selected: selected == categories[i],
                      onSelected: (_) {
                        setState(() => _category = categories[i]);
                      },
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 2),
            child: Row(
              children: [
                Text(
                  selected == 'الكل' ? 'كل الكتب' : selected,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(width: 8),
                Text(
                  '${books.length} كتابًا',
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.primary),
                ),
                const Spacer(),
                Icon(Icons.sort_rounded, size: 14, color: scheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text('الأكثر شهرة أولًا', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Expanded(
            child: books.isEmpty
                ? ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                    children: [
                      EmptyState(
                        icon: Icons.menu_book_rounded,
                        title: 'لا توجد كتب في هذا التصنيف',
                        message: 'جرّب تصنيفًا آخر، أو أضف كتابًا جديدًا من الشاشة الرئيسية.',
                        actionLabel: 'عرض كل الكتب',
                        onAction: () => setState(() => _category = 'الكل'),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 100),
                    itemCount: books.length,
                    itemBuilder: (context, index) {
                      final book = books[index];
                      return BookListTile(
                        book: book,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => BookDetailScreen(book: book),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
