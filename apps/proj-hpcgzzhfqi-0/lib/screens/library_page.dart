import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/books.dart';
import '../models/book.dart';
import '../state/library_controller.dart';
import '../utils/format.dart';
import '../widgets/book_cover.dart';
import '../widgets/book_details_sheet.dart';
import '../widgets/empty_state.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({
    super.key,
    required this.controller,
    required this.onOpenSearch,
    required this.onOpenBook,
  });

  final LibraryController controller;
  final VoidCallback onOpenSearch;
  final ValueChanged<Book> onOpenBook;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  String _filter = 'الكل';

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

  String _resultLabel(int count) {
    if (_filter == 'الكل') {
      return '${arNum(count)} كتب في المكتبة';
    }
    if (_filter == 'عربية') {
      return '${arNum(count)} كتب عربية';
    }
    if (_filter == 'عالمية') {
      return '${arNum(count)} كتب عالمية';
    }
    return '${arNum(count)} كتب في تصنيف $_filter';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, child) {
        final controller = widget.controller;
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final screenWidth = MediaQuery.sizeOf(context).width;
        final sidePadding = math.max(16.0, (screenWidth - 760) / 2);
        final contentWidth = math.min(screenWidth, 760.0) - 32;
        final columns = contentWidth >= 620 ? 3 : 2;
        const gap = 12.0;
        final cardWidth = (contentWidth - gap * (columns - 1)) / columns;
        final coverHeight = cardWidth * 4 / 3;
        final scaler = MediaQuery.textScalerOf(context);
        final titleLine = scaler.scale(15) * 1.35;
        final authorLine = scaler.scale(13) * 1.35;
        final cardExtent =
            coverHeight + 12 + titleLine * 2 + authorLine + 6;
        final filtered = controller.filteredBooks(_filter);
        final lastBook = controller.lastReadBook;
        final featured = controller.books.isEmpty ? null : controller.books.first;

        return CustomScrollView(
          key: const PageStorageKey<String>('library-scroll'),
          slivers: [
            SliverAppBar.large(
              pinned: true,
              title: const Text('مكتبة النص'),
              backgroundColor: scheme.surface,
              surfaceTintColor: scheme.surface,
              actions: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: IconButton(
                    tooltip: 'البحث في المكتبة',
                    icon: const Icon(Icons.search_rounded),
                    onPressed: widget.onOpenSearch,
                  ),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SearchEntry(onTap: widget.onOpenSearch),
                        if (lastBook != null) ...[
                          const SizedBox(height: 16),
                          _ContinueCard(
                            book: lastBook,
                            controller: controller,
                            onContinue: () => widget.onOpenBook(lastBook),
                          ),
                        ] else if (featured != null) ...[
                          const SizedBox(height: 16),
                          _FeaturedCard(
                            book: featured,
                            controller: controller,
                            onRead: () => _openDetails(featured),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 22, bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: sidePadding),
                      child: Text(
                        'تصفّح المكتبة',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: sidePadding),
                      child: Row(
                        children: [
                          for (final filter in kLibraryFilters)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 8),
                              child: _FilterChip(
                                label: filter,
                                selected: _filter == filter,
                                onSelected: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _filter = filter);
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  sidePadding,
                  6,
                  sidePadding,
                  12,
                ),
                child: Text(
                  _resultLabel(filtered.length),
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (filtered.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.menu_book_outlined,
                  title: 'لا كتب في هذا التصنيف',
                  message: 'جرّب تصنيفًا آخر أو اعرض كل الكتب الموجودة في المكتبة.',
                  actionLabel: 'عرض كل الكتب',
                  actionIcon: Icons.local_library_outlined,
                  onAction: () => setState(() => _filter = 'الكل'),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  sidePadding,
                  0,
                  sidePadding,
                  32,
                ),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: gap,
                    mainAxisSpacing: 16,
                    mainAxisExtent: cardExtent,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final book = filtered[index];
                      return _BookCard(
                        book: book,
                        coverHeight: coverHeight,
                        downloaded: controller.isDownloaded(book.id),
                        downloading: controller.isDownloading(book.id),
                        downloadProgress:
                            controller.downloadProgressFor(book.id),
                        onTap: () => _openDetails(book),
                      );
                    },
                    childCount: filtered.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: scheme.primary,
      backgroundColor: scheme.surfaceContainerHigh,
      side: BorderSide(
        color: selected ? scheme.primary : scheme.outlineVariant,
      ),
      labelStyle: TextStyle(
        fontSize: 14,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
        color: selected ? scheme.onPrimary : scheme.onSurface,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (_) => onSelected(),
    );
  }
}

class _SearchEntry extends StatelessWidget {
  const _SearchEntry({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: 'ابحث عن كتاب أو مؤلف',
      excludeSemantics: true,
      child: Material(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: scheme.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'ابحث عن كتاب أو مؤلف',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.tune_rounded,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.book,
    required this.controller,
    required this.onContinue,
  });

  final Book book;
  final LibraryController controller;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final progress = controller.readingProgressFor(book.id);
    final finished = controller.isFinished(book.id);
    final onContainer = scheme.onPrimaryContainer;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: scheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 60,
                    height: 82,
                    child: BookCoverStatus(
                      book: book,
                      downloaded: controller.isDownloaded(book.id),
                      downloading: controller.isDownloading(book.id),
                      downloadProgress: controller.downloadProgressFor(book.id),
                      borderRadius: 12,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          finished ? 'أتممت القراءة' : 'أكمل القراءة',
                          style: textTheme.labelLarge?.copyWith(
                            color: onContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          book.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            color: onContainer,
                            fontWeight: FontWeight.w800,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          book.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: onContainer.withValues(alpha: 0.82),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            color: scheme.primary,
                            backgroundColor:
                                onContainer.withValues(alpha: 0.14),
                            semanticsLabel: 'تقدم القراءة',
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          finished
                              ? 'أنهيت هذا المقتطف'
                              : 'تقدم القراءة ${arPercent(progress)}',
                          style: textTheme.labelSmall?.copyWith(
                            color: onContainer.withValues(alpha: 0.86),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: onContinue,
                    icon: Icon(
                      finished ? Icons.replay_rounded : Icons.menu_book_rounded,
                    ),
                    label: Text(finished ? 'اقرأ مجددًا' : 'متابعة'),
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

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({
    required this.book,
    required this.controller,
    required this.onRead,
  });

  final Book book;
  final LibraryController controller;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 72,
                height: 96,
                child: BookCoverStatus(
                  book: book,
                  downloaded: controller.isDownloaded(book.id),
                  downloading: controller.isDownloading(book.id),
                  downloadProgress: controller.downloadProgressFor(book.id),
                  borderRadius: 14,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مختار لك',
                      style: textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.title,
                      style: textTheme.titleLarge?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      book.author,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      book.tagline,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onRead,
              icon: const Icon(Icons.menu_book_rounded),
              label: const Text('ابدأ القراءة'),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  const _BookCard({
    required this.book,
    required this.coverHeight,
    required this.downloaded,
    required this.downloading,
    required this.downloadProgress,
    required this.onTap,
  });

  final Book book;
  final double coverHeight;
  final bool downloaded;
  final bool downloading;
  final double downloadProgress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final status = downloaded
        ? '، متاح دون إنترنت'
        : downloading
        ? '، جارٍ التحميل ${arPercent(downloadProgress)}'
        : '';
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '${book.title}، ${book.author}$status',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                height: coverHeight,
                child: BookCoverStatus(
                  book: book,
                  downloaded: downloaded,
                  downloading: downloading,
                  downloadProgress: downloadProgress,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                book.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  height: 1.35,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
