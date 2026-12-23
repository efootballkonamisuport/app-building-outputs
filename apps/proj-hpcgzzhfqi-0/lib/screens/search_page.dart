import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/book.dart';
import '../state/library_controller.dart';
import '../utils/format.dart';
import '../widgets/book_cover.dart';
import '../widgets/book_details_sheet.dart';
import '../widgets/empty_state.dart';

const List<(String, IconData)> _searchSuggestions = [
  ('رحلات', Icons.explore_outlined),
  ('فلسفة', Icons.self_improvement_rounded),
  ('غموض', Icons.search_rounded),
  ('خيال', Icons.auto_awesome_outlined),
  ('رواية', Icons.castle_outlined),
  ('حكمة', Icons.auto_stories_outlined),
];

class SearchPage extends StatefulWidget {
  const SearchPage({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onOpenBook,
  });

  final LibraryController controller;
  final FocusNode focusNode;
  final ValueChanged<Book> onOpenBook;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final TextEditingController _textController;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _applyQuery(String value) {
    _textController.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    setState(() => _query = value);
  }

  void _clearQuery() {
    _textController.clear();
    setState(() => _query = '');
  }

  Future<void> _openDetails(Book book) async {
    HapticFeedback.selectionClick();
    final result = await showBookDetailsSheet(
      context: context,
      controller: widget.controller,
      book: book,
    );
    if (!mounted) {
      return;
    }
    if (result == BookDetailResult.read) {
      widget.onOpenBook(book);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        AppBar(
          title: const Text('البحث'),
          backgroundColor: scheme.surface,
          surfaceTintColor: scheme.surface,
          scrolledUnderElevation: 0,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
          child: SearchBar(
            controller: _textController,
            focusNode: widget.focusNode,
            hintText: 'ابحث عن كتاب أو مؤلف',
            leading: const Icon(Icons.search_rounded),
            trailing: [
              if (_query.isNotEmpty)
                IconButton(
                  tooltip: 'مسح البحث',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    _clearQuery();
                  },
                ),
            ],
            onChanged: (value) => setState(() => _query = value),
            onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            textInputAction: TextInputAction.search,
          ),
        ),
        Expanded(
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, child) {
              final query = _query.trim();
              if (query.isEmpty) {
                return _buildDiscover(context);
              }
              final results = widget.controller.search(query);
              if (results.isEmpty) {
                return _buildNoResults(context);
              }
              return _buildResults(context, results);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDiscover(BuildContext context) {
    final controller = widget.controller;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final picks = <Book>[];
    for (final index in const [0, 4, 5]) {
      if (index < controller.books.length) {
        picks.add(controller.books[index]);
      }
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.max(16.0, (constraints.maxWidth - 760) / 2);
        return SingleChildScrollView(
          key: const PageStorageKey<String>('search-discover'),
          padding: EdgeInsets.fromLTRB(side, 8, side, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'اقتراحات للاستكشاف',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'اختر موضوعًا أو ابدأ بالبحث عن اسم مؤلف.',
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final suggestion in _searchSuggestions)
                    ActionChip(
                      label: Text(suggestion.$1),
                      avatar: Icon(suggestion.$2, size: 18),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        _applyQuery(suggestion.$1);
                      },
                    ),
                ],
              ),
              if (picks.isNotEmpty) ...[
                const SizedBox(height: 26),
                Text(
                  'مقترحات لك',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                for (final book in picks)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _SearchResultCard(
                      book: book,
                      downloaded: controller.isDownloaded(book.id),
                      downloading: controller.isDownloading(book.id),
                      downloadProgress:
                          controller.downloadProgressFor(book.id),
                      onTap: () => _openDetails(book),
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildNoResults(BuildContext context) {
    return EmptyState(
      icon: Icons.search_off_rounded,
      title: 'لم نعثر على نتائج',
      message: 'جرّب كلمة أقصر، أو ابحث باسم المؤلف، أو اختر موضوعًا من الاقتراحات.',
      actionLabel: 'مسح البحث',
      actionIcon: Icons.close_rounded,
      onAction: () {
        HapticFeedback.selectionClick();
        _clearQuery();
      },
      footer: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final suggestion in _searchSuggestions.take(4))
            ActionChip(
              label: Text(suggestion.$1),
              onPressed: () {
                HapticFeedback.selectionClick();
                _applyQuery(suggestion.$1);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context, List<Book> results) {
    final controller = widget.controller;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.max(16.0, (constraints.maxWidth - 760) / 2);
        return ListView.separated(
          padding: EdgeInsets.fromLTRB(side, 8, side, 32),
          itemCount: results.length + 1,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'نتائج البحث',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      resultCountLabel(results.length),
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }
            final book = results[index - 1];
            return _SearchResultCard(
              book: book,
              downloaded: controller.isDownloaded(book.id),
              downloading: controller.isDownloading(book.id),
              downloadProgress: controller.downloadProgressFor(book.id),
              onTap: () => _openDetails(book),
            );
          },
        );
      },
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({
    required this.book,
    required this.downloaded,
    required this.downloading,
    required this.downloadProgress,
    required this.onTap,
  });

  final Book book;
  final bool downloaded;
  final bool downloading;
  final double downloadProgress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final status = downloading
        ? 'جارٍ التحميل ${arPercent(downloadProgress)}'
        : downloaded
        ? 'متاح دون إنترنت'
        : null;
    final meta = [
      book.originLabel,
      book.genre,
      if (status != null) status,
    ].join('، ');
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '${book.title}، ${book.author}، $meta',
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 68,
                  height: 92,
                  child: BookCoverStatus(
                    book: book,
                    downloaded: downloaded,
                    downloading: downloading,
                    downloadProgress: downloadProgress,
                    borderRadius: 14,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        book.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        meta,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        book.tagline,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
