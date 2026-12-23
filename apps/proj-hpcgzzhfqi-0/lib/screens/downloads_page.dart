import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/book.dart';
import '../state/library_controller.dart';
import '../utils/format.dart';
import '../widgets/book_cover.dart';
import '../widgets/book_details_sheet.dart';
import '../widgets/empty_state.dart';

class DownloadsPage extends StatelessWidget {
  const DownloadsPage({
    super.key,
    required this.controller,
    required this.onBrowseLibrary,
    required this.onOpenBook,
  });

  final LibraryController controller;
  final VoidCallback onBrowseLibrary;
  final ValueChanged<Book> onOpenBook;

  Future<void> _openDetails(BuildContext context, Book book) async {
    HapticFeedback.selectionClick();
    final result = await showBookDetailsSheet(
      context: context,
      controller: controller,
      book: book,
    );
    if (!context.mounted) {
      return;
    }
    if (result == BookDetailResult.read) {
      onOpenBook(book);
    }
  }

  void _removeDownload(BuildContext context, Book book) {
    HapticFeedback.selectionClick();
    controller.removeDownload(book.id);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('أُزيل «${book.title}» من التنزيلات'),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () => controller.startDownload(book),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final scheme = Theme.of(context).colorScheme;
        final downloading = controller.downloadingBooks;
        final downloaded = controller.downloadedBooks;
        final isEmpty = downloading.isEmpty && downloaded.isEmpty;
        return CustomScrollView(
          key: const PageStorageKey<String>('downloads-scroll'),
          slivers: [
            SliverAppBar(
              pinned: true,
              title: const Text('التنزيلات'),
              backgroundColor: scheme.surface,
              surfaceTintColor: scheme.surface,
              scrolledUnderElevation: 2,
            ),
            if (isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.download_for_offline_outlined,
                  title: 'لا كتب محفوظة بعد',
                  message:
                      'حمّل أي كتاب من المكتبة ليظل متاحًا لك دون إنترنت، وتستطيع متابعة قراءته في أي وقت.',
                  actionLabel: 'تصفّح المكتبة',
                  actionIcon: Icons.local_library_outlined,
                  onAction: onBrowseLibrary,
                ),
              )
            else
              SliverToBoxAdapter(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final side = math.max(
                      16.0,
                      (constraints.maxWidth - 760) / 2,
                    );
                    return Padding(
                      padding: EdgeInsets.fromLTRB(side, 8, side, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (downloading.isNotEmpty) ...[
                            _SectionHeader(
                              icon: Icons.downloading_rounded,
                              title: 'قيد التحميل',
                              count: downloading.length,
                            ),
                            const SizedBox(height: 12),
                            for (final book in downloading)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _DownloadingCard(
                                  book: book,
                                  progress:
                                      controller.downloadProgressFor(book.id),
                                  onCancel: () {
                                    HapticFeedback.lightImpact();
                                    controller.cancelDownload(book.id);
                                  },
                                ),
                              ),
                          ],
                          if (downloading.isNotEmpty &&
                              downloaded.isNotEmpty)
                            const SizedBox(height: 14),
                          if (downloaded.isNotEmpty) ...[
                            _SectionHeader(
                              icon: Icons.offline_pin_rounded,
                              title: 'جاهز دون إنترنت',
                              count: downloaded.length,
                            ),
                            const SizedBox(height: 12),
                            for (final book in downloaded)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _OfflineCard(
                                  book: book,
                                  readingProgress:
                                      controller.readingProgressFor(book.id),
                                  finished: controller.isFinished(book.id),
                                  onDetails: () => _openDetails(context, book),
                                  onRead: () => onOpenBook(book),
                                  onRemove: () =>
                                      _removeDownload(context, book),
                                ),
                              ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.count,
  });

  final IconData icon;
  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: scheme.onSecondaryContainer),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            arNum(count),
            style: textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _DownloadingCard extends StatelessWidget {
  const _DownloadingCard({
    required this.book,
    required this.progress,
    required this.onCancel,
  });

  final Book book;
  final double progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 64,
            child: BookCover(book: book, borderRadius: 10),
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
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: scheme.surfaceContainerHighest,
                    semanticsLabel: 'تقدم التحميل',
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'جارٍ التحميل',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      arPercent(progress),
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'إلغاء التحميل',
            icon: const Icon(Icons.close_rounded),
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}

class _OfflineCard extends StatelessWidget {
  const _OfflineCard({
    required this.book,
    required this.readingProgress,
    required this.finished,
    required this.onDetails,
    required this.onRead,
    required this.onRemove,
  });

  final Book book;
  final double readingProgress;
  final bool finished;
  final VoidCallback onDetails;
  final VoidCallback onRead;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final progressLabel = finished
        ? 'أتممت القراءة'
        : readingProgress > 0
        ? 'تقدم القراءة ${arPercent(readingProgress)}'
        : 'لم تبدأ القراءة بعد';
    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onDetails,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 60,
                height: 80,
                child: BookCoverStatus(
                  book: book,
                  downloaded: true,
                  downloading: false,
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
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.35,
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
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'جاهز للقراءة دون إنترنت',
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      progressLabel,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton.filledTonal(
                    tooltip: 'اقرأ الكتاب',
                    icon: const Icon(Icons.menu_book_rounded),
                    onPressed: onRead,
                  ),
                  const SizedBox(height: 2),
                  IconButton(
                    tooltip: 'إزالة من التنزيلات',
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: onRemove,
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
