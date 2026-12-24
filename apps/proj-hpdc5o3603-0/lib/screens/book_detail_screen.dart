import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/cards.dart';
import '../widgets/covers.dart';
import '../widgets/shelf_picker.dart';
import 'audio_player_screen.dart';
import 'reader_screen.dart';

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({super.key, required this.book});

  final Book book;

  void _openReader(BuildContext context, {int? chapterIndex}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReaderScreen(book: book, chapterIndex: chapterIndex),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = LibraryScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final progress = state.progressFor(book.id);
    final finished = progress?.finished ?? false;
    final fraction = state.readingFraction(book);
    final started = fraction > 0.001;
    final favorite = state.isFavorite(book.id);
    final audioProgress = state.audioProgressFor(book.id);

    final readLabel = finished
        ? 'أعد القراءة'
        : started
            ? 'أكمل القراءة • ${(fraction * 100).round()}%'
            : 'اقرأ الآن';

    final similar = state.books
        .where((b) => b.id != book.id && b.category == book.category)
        .toList();
    for (final b in state.books) {
      if (similar.length >= 6) break;
      if (b.id != book.id && !similar.contains(b)) similar.add(b);
    }

    final readUpTo = progress == null
        ? 0
        : finished
            ? book.chapters.length
            : progress.chapterIndex;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الكتاب'),
        actions: [
          IconButton(
            tooltip: favorite ? 'إزالة من المفضلة' : 'أضف إلى المفضلة',
            onPressed: () {
              state.toggleFavorite(book.id);
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      state.isFavorite(book.id)
                          ? 'أُضيف «${book.title}» إلى المفضلة'
                          : 'أُزيل «${book.title}» من المفضلة',
                    ),
                  ),
                );
            },
            icon: Icon(
              favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: favorite ? scheme.primary : null,
            ),
          ),
          IconButton(
            tooltip: 'أضف إلى رف',
            onPressed: () => showShelfPicker(context, book),
            icon: const Icon(Icons.bookmark_add_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Center(
            child: BookCover(
              title: book.title,
              author: book.author,
              paletteIndex: book.palette,
              category: book.category,
              width: 164,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            book.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            book.author,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              InfoPill(
                icon: iconForCategory(book.category),
                label: book.category,
                highlighted: true,
              ),
              InfoPill(
                icon: Icons.menu_book_rounded,
                label: '${book.chapters.length} فصول',
              ),
              InfoPill(
                icon: Icons.schedule_rounded,
                label: '${book.readMinutes} دقيقة',
              ),
              if (book.hasAudio)
                InfoPill(
                  icon: Icons.headphones_rounded,
                  label: '${book.audioMinutes} د صوتية',
                ),
              InfoPill(
                icon: Icons.star_rounded,
                label: book.rating.toStringAsFixed(1),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _openReader(context),
              icon: const Icon(Icons.auto_stories_rounded),
              label: Text(readLabel),
            ),
          ),
          if (book.hasAudio) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AudioPlayerScreen(book: book),
                  ),
                ),
                icon: const Icon(Icons.headphones_rounded),
                label: Text(
                  audioProgress == null ? 'استمع الآن' : 'أكمل الاستماع',
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: () => state.toggleFavorite(book.id),
                  icon: Icon(
                    favorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 20,
                  ),
                  label: Text(favorite ? 'في المفضلة' : 'مفضلة'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: () => showShelfPicker(context, book),
                  icon: const Icon(Icons.bookmark_add_outlined, size: 20),
                  label: const Text('إلى رف'),
                ),
              ),
            ],
          ),
          if (started) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        finished
                            ? Icons.verified_rounded
                            : Icons.timelapse_rounded,
                        color: scheme.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          finished ? 'أنهيت هذا الكتاب' : 'تقدمك في القراءة',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        '${(fraction * 100).round()}%',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ThinProgress(value: fraction),
                  const SizedBox(height: 8),
                  Text(
                    finished
                        ? 'يمكنك قراءته من جديد في أي وقت'
                        : 'الفصل ${(progress?.chapterIndex ?? 0) + 1} من ${book.chapters.length}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text(
            'نبذة عن الكتاب',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            book.description,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              fontSize: 15.5,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 26),
          SectionHeader(
            title: 'الفصول',
            subtitle: '${book.chapters.length} فصول • ${book.words} كلمة',
          ),
          for (var i = 0; i < book.chapters.length; i++)
            _ChapterRow(
              index: i,
              chapter: book.chapters[i],
              done: i < readUpTo,
              isCurrent: !finished &&
                  progress != null &&
                  progress.chapterIndex == i,
              onTap: () => _openReader(context, chapterIndex: i),
            ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'قد يعجبك أيضًا'),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < similar.length; i++)
                  Padding(
                    padding: EdgeInsets.only(left: i == similar.length - 1 ? 0 : 14),
                    child: BookCard(
                      book: similar[i],
                      width: 114,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => BookDetailScreen(book: similar[i]),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChapterRow extends StatelessWidget {
  const _ChapterRow({
    required this.index,
    required this.chapter,
    required this.done,
    required this.isCurrent,
    required this.onTap,
  });

  final int index;
  final Chapter chapter;
  final bool done;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: isCurrent
            ? scheme.primaryContainer.withValues(alpha: 0.45)
            : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                  ),
                  child: done
                      ? Icon(Icons.check_rounded, size: 20, color: scheme.onPrimary)
                      : Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        chapter.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${chapter.readMinutes} دقائق قراءة${isCurrent ? ' • توقفت هنا' : ''}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isCurrent ? scheme.primary : null,
                          fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.play_circle_outline_rounded,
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
