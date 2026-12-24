import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/cards.dart';
import 'book_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) => setState(() => _query = value);

  void _applySuggestion(String value) {
    _controller.text = value;
    _controller.selection = TextSelection.collapsed(offset: value.length);
    _focusNode.unfocus();
    setState(() => _query = value);
  }

  void _clear() {
    _controller.clear();
    setState(() => _query = '');
    _focusNode.requestFocus();
  }

  void _openBook(Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BookDetailScreen(book: book)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = LibraryScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final trimmed = _query.trim();
    final results = state.search(trimmed);

    return Scaffold(
      appBar: AppBar(title: const Text('البحث')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              onSubmitted: (_) => _focusNode.unfocus(),
              decoration: InputDecoration(
                hintText: 'ابحث عن كتاب، مؤلف، أو تصنيف...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'مسح البحث',
                        onPressed: _clear,
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          Expanded(
            child: trimmed.isEmpty
                ? _buildSuggestions(context, state)
                : results.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                        children: [
                          EmptyState(
                            icon: Icons.search_off_rounded,
                            title: 'لا توجد نتائج لـ «$trimmed»',
                            message:
                                'جرّب كلمة أقصر، أو ابحث باسم المؤلف أو التصنيف أو بكلمة من نص الكتاب.',
                            actionLabel: 'مسح البحث',
                            onAction: _clear,
                          ),
                        ],
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 2, 20, 40),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                Icon(Icons.auto_awesome_rounded,
                                    size: 15, color: scheme.primary),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'وجدنا ${results.length} من الكتب لـ «$trimmed»',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: scheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          for (final book in results)
                            BookListTile(
                              book: book,
                              onTap: () => _openBook(book),
                            ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions(BuildContext context, LibraryState state) {
    final theme = Theme.of(context);
    final authors = <String>[];
    for (final book in state.books) {
      if (!authors.contains(book.author)) authors.add(book.author);
    }
    final featured = state.books.where((b) => b.featured).take(3).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 40),
      children: [
        Text(
          'ابحث بسرعة',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          'اختر مؤلفًا أو تصنيفًا، أو اكتب أي كلمة تتذكرها من الكتاب.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 18),
        Text(
          'مؤلفون بارزون',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final author in authors.take(9))
              ActionChip(
                avatar: const Icon(Icons.edit_rounded, size: 16),
                label: Text(author),
                onPressed: () => _applySuggestion(author),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'تصنيفات',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in state.categories)
              ActionChip(
                avatar: Icon(iconForCategory(category), size: 16),
                label: Text(category),
                onPressed: () => _applySuggestion(category),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'كتب مختارة',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        for (final book in featured)
          BookListTile(book: book, onTap: () => _openBook(book)),
      ],
    );
  }
}
