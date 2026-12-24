import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/add_book_sheet.dart';
import '../widgets/cards.dart';
import '../widgets/covers.dart';
import 'audio_player_screen.dart';
import 'book_detail_screen.dart';
import 'podcast_detail_screen.dart';
import 'reader_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenCategory,
    required this.onOpenListen,
  });

  final ValueChanged<String> onOpenCategory;
  final VoidCallback onOpenListen;

  void _openBook(BuildContext context, Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BookDetailScreen(book: book)),
    );
  }

  Future<void> _addBook(BuildContext context) async {
    final book = await showAddBookSheet(context);
    if (book == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('أُضيف «${book.title}» إلى مكتبتك'),
          action: SnackBarAction(
            label: 'اقرأ الآن',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ReaderScreen(book: book),
                ),
              );
            },
          ),
        ),
      );
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BookDetailScreen(book: book)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = LibraryScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final lastBook = state.lastReadBook;
    final lastProgress =
        lastBook == null ? null : state.progressFor(lastBook.id);

    final featured = state.books.where((b) => b.featured).toList();
    for (final book in state.books) {
      if (featured.length >= 8) break;
      if (!featured.contains(book)) featured.add(book);
    }

    final audioBooks = state.books.where((b) => b.hasAudio).toList();
    final userBooks = state.books.where((b) => b.userAdded).toList();
    final categories = state.categories;
    final podcasts = state.podcasts;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addBook(context),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'إضافة كتاب',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            title: const Text(
              'مكتبة الأدب العربي',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
            ),
            actions: [
              IconButton(
                tooltip: 'البحث في المكتبة',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SearchScreen(),
                  ),
                ),
                icon: const Icon(Icons.search_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(
                  'خير جليس في الزمان كتاب',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'أهلًا بك في مكتبتك',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  '${state.books.length} كتابًا • ${audioBooks.length} كتب صوتية • ${podcasts.length} بودكاست • قراءة واستماع دون اتصال',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 20),
                if (lastBook != null && lastProgress != null) ...[
                  const SectionHeader(
                    title: 'متابعة القراءة',
                    subtitle: 'عُد إلى حيث توقفت',
                  ),
                  _ContinueReadingCard(
                    book: lastBook,
                    chapterIndex: lastProgress.chapterIndex,
                    fraction: state.readingFraction(lastBook),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ReaderScreen(book: lastBook),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                ],
                const SectionHeader(
                  title: 'مختارات لك',
                  subtitle: 'أعمال خالدة وروايات مختارة بعناية',
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < featured.length; i++)
                        Padding(
                          padding: EdgeInsets.only(
                            left: i == featured.length - 1 ? 0 : 14,
                          ),
                          child: BookCard(
                            book: featured[i],
                            width: 124,
                            onTap: () => _openBook(context, featured[i]),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const SectionHeader(
                  title: 'تصنيفات المكتبة',
                  subtitle: 'اختر تصنيفًا واستكشف كتبه',
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < categories.length; i++)
                          Padding(
                            padding: EdgeInsets.only(
                              left: i == categories.length - 1 ? 0 : 10,
                            ),
                            child: _CategoryTile(
                              category: categories[i],
                              count: state.books
                                  .where((b) => b.category == categories[i])
                                  .length,
                              paletteIndex: i + 4,
                              onTap: () => onOpenCategory(categories[i]),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (userBooks.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const SectionHeader(
                    title: 'أضفتها أنت',
                    subtitle: 'كتبك الخاصة المحفوظة في مكتبتك',
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < userBooks.length; i++)
                          Padding(
                            padding: EdgeInsets.only(
                              left: i == userBooks.length - 1 ? 0 : 14,
                            ),
                            child: BookCard(
                              book: userBooks[i],
                              width: 114,
                              subtitle: '${userBooks[i].chapters.length} فصول',
                              onTap: () => _openBook(context, userBooks[i]),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                if (audioBooks.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  SectionHeader(
                    title: 'كتب صوتية',
                    subtitle: 'استمع إلى كتبك المفضلة بصوت راقٍ',
                    actionLabel: 'المزيد',
                    onAction: onOpenListen,
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < audioBooks.length; i++)
                          Padding(
                            padding: EdgeInsets.only(
                              left: i == audioBooks.length - 1 ? 0 : 14,
                            ),
                            child: AudiobookCard(
                              book: audioBooks[i],
                              width: 124,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      AudioPlayerScreen(book: audioBooks[i]),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'بودكاست عربي',
                  subtitle: 'برامج ثقافية وأدبية وفكرية',
                  actionLabel: 'المزيد',
                  onAction: onOpenListen,
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < podcasts.length; i++)
                        Padding(
                          padding: EdgeInsets.only(
                            left: i == podcasts.length - 1 ? 0 : 12,
                          ),
                          child: _PodcastMiniCard(
                            podcast: podcasts[i],
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    PodcastDetailScreen(podcast: podcasts[i]),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _AddBookBanner(onTap: () => _addBook(context)),
                const SizedBox(height: 120),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinueReadingCard extends StatelessWidget {
  const _ContinueReadingCard({
    required this.book,
    required this.chapterIndex,
    required this.fraction,
    required this.onTap,
  });

  final Book book;
  final int chapterIndex;
  final double fraction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCover(
                title: book.title,
                author: book.author,
                paletteIndex: book.palette,
                category: book.category,
                width: 80,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'الفصل ${chapterIndex + 1} من ${book.chapters.length}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: ThinProgress(value: fraction, height: 5)),
                        const SizedBox(width: 8),
                        Text(
                          '${(fraction * 100).round()}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 42),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        textStyle: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      onPressed: onTap,
                      icon: const Icon(Icons.auto_stories_rounded, size: 18),
                      label: const Text('أكمل القراءة'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.count,
    required this.paletteIndex,
    required this.onTap,
  });

  final String category;
  final int count;
  final int paletteIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = coverPalette(paletteIndex);
    final radius = BorderRadius.circular(18);
    return SizedBox(
      width: 128,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [palette.top, palette.bottom],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: 0.24),
                      border: Border.all(
                        color: palette.accent.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Icon(
                      iconForCategory(category),
                      size: 20,
                      color: palette.accent,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    category,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFFFF8EC),
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$count ${count == 1 ? 'كتاب' : 'كتب'}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PodcastMiniCard extends StatelessWidget {
  const _PodcastMiniCard({required this.podcast, required this.onTap});

  final Podcast podcast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SizedBox(
      width: 158,
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                PodcastArt(paletteIndex: podcast.palette, size: 74, icon: Icons.mic_rounded),
                const SizedBox(height: 10),
                Text(
                  podcast.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Text(
                  podcast.host,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                MetaText(
                  icon: Icons.graphic_eq_rounded,
                  label: '${podcast.episodes.length} حلقات',
                  color: scheme.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddBookBanner extends StatelessWidget {
  const _AddBookBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.primaryContainer,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.onPrimaryContainer.withValues(alpha: 0.1),
                ),
                child: Icon(
                  Icons.library_add_rounded,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'هل لديك كتاب تحبه؟',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'أضفه بنصه الكامل إلى مكتبتك، وسيُحفظ للقراءة دون اتصال.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_back_rounded,
                color: scheme.onPrimaryContainer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
