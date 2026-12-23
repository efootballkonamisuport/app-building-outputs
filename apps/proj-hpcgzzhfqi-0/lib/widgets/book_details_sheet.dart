import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/book.dart';
import '../state/library_controller.dart';
import '../utils/format.dart';
import 'book_cover.dart';

enum BookDetailResult { read }

Future<BookDetailResult?> showBookDetailsSheet({
  required BuildContext context,
  required LibraryController controller,
  required Book book,
}) {
  return showModalBottomSheet<BookDetailResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        minChildSize: 0.6,
        maxChildSize: 0.96,
        snap: true,
        snapSizes: const [0.6, 0.9, 0.96],
        builder: (context, scrollController) {
          return _BookDetailsSheet(
            controller: controller,
            book: book,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

class _BookDetailsSheet extends StatelessWidget {
  const _BookDetailsSheet({
    required this.controller,
    required this.book,
    required this.scrollController,
  });

  final LibraryController controller;
  final Book book;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final downloaded = controller.isDownloaded(book.id);
        final downloading = controller.isDownloading(book.id);
        final progress = controller.downloadProgressFor(book.id);
        final readingProgress = controller.readingProgressFor(book.id);
        return Column(
          children: [
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 96,
                        height: 128,
                        child: BookCoverStatus(
                          book: book,
                          downloaded: downloaded,
                          downloading: downloading,
                          downloadProgress: progress,
                          borderRadius: 18,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              book.title,
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                height: 1.3,
                                color: scheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              book.author,
                              style: textTheme.titleSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _InfoTag(
                                  icon: Icons.public_rounded,
                                  label: book.originLabel,
                                ),
                                _InfoTag(
                                  icon: Icons.sell_outlined,
                                  label: book.genre,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    book.tagline,
                    style: textTheme.titleMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    book.description,
                    style: textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _InfoTag(
                        icon: Icons.menu_book_outlined,
                        label: '${arNum(book.chapterCount)} فصول',
                      ),
                      _InfoTag(
                        icon: Icons.schedule_rounded,
                        label: '${arNum(book.minutes)} دقائق قراءة',
                      ),
                      const _InfoTag(
                        icon: Icons.dark_mode_outlined,
                        label: 'نص متصل على خلفية سوداء',
                      ),
                    ],
                  ),
                  if (readingProgress > 0) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                readingProgress >= 0.995
                                    ? Icons.task_alt_rounded
                                    : Icons.auto_stories_rounded,
                                size: 18,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  readingProgress >= 0.995
                                      ? 'أتممت قراءة هذا المقتطف'
                                      : 'تقدمك في القراءة',
                                  style: textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: scheme.onSurface,
                                  ),
                                ),
                              ),
                              Text(
                                arPercent(readingProgress),
                                style: textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: scheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: readingProgress,
                              minHeight: 8,
                              backgroundColor: scheme.surfaceContainerHighest,
                              semanticsLabel: 'تقدم القراءة',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'فصول المقتطف',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        '${arNum(book.chapterCount)} فصول',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (var index = 0; index < book.chapters.length; index++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: scheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              arNum(index + 1),
                              style: textTheme.labelLarge?.copyWith(
                                color: scheme.onSecondaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'الفصل ${chapterOrdinal(index + 1)}',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  book.chapters[index].title,
                                  style: textTheme.titleSmall?.copyWith(
                                    color: scheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            _ActionArea(
              controller: controller,
              book: book,
              downloaded: downloaded,
              downloading: downloading,
              progress: progress,
            ),
          ],
        );
      },
    );
  }
}

class _ActionArea extends StatelessWidget {
  const _ActionArea({
    required this.controller,
    required this.book,
    required this.downloaded,
    required this.downloading,
    required this.progress,
  });

  final LibraryController controller;
  final Book book;
  final bool downloaded;
  final bool downloading;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        ),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        child: _buildActions(context, scheme, textTheme),
      ),
    );
  }

  Widget _buildActions(
    BuildContext context,
    ColorScheme scheme,
    TextTheme textTheme,
  ) {
    if (downloading) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'جارٍ التحميل ${arPercent(progress)}',
            style: textTheme.labelLarge?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: scheme.surfaceContainerHighest,
              semanticsLabel: 'تقدم التحميل',
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () {
              HapticFeedback.lightImpact();
              controller.cancelDownload(book.id);
            },
            icon: const Icon(Icons.close_rounded),
            label: const Text('إيقاف التحميل'),
          ),
        ],
      );
    }

    if (downloaded) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle_rounded, size: 20, color: scheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'متاح للقراءة دون إنترنت',
                  style: textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              HapticFeedback.selectionClick();
              Navigator.of(context).pop(BookDetailResult.read);
            },
            icon: const Icon(Icons.menu_book_rounded),
            label: const Text('اقرأ الآن'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              HapticFeedback.selectionClick();
              controller.removeDownload(book.id);
            },
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('إزالة من التنزيلات'),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: () {
            HapticFeedback.lightImpact();
            controller.startDownload(book);
          },
          icon: const Icon(Icons.download_rounded),
          label: const Text('تحميل للقراءة دون إنترنت'),
        ),
        const SizedBox(height: 6),
        TextButton.icon(
          onPressed: () {
            HapticFeedback.selectionClick();
            Navigator.of(context).pop(BookDetailResult.read);
          },
          icon: const Icon(Icons.menu_book_outlined),
          label: const Text('قراءة فورية دون تحميل'),
        ),
      ],
    );
  }
}

class _InfoTag extends StatelessWidget {
  const _InfoTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
