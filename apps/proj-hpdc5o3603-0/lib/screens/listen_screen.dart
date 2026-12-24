import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../widgets/cards.dart';
import '../widgets/covers.dart';
import 'audio_player_screen.dart';
import 'podcast_detail_screen.dart';

class ListenScreen extends StatefulWidget {
  const ListenScreen({super.key});

  @override
  State<ListenScreen> createState() => _ListenScreenState();
}

class _ListenScreenState extends State<ListenScreen> {
  String _tab = 'books';

  void _openPlayer(BuildContext context, Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AudioPlayerScreen(book: book),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = LibraryScope.of(context);
    final audioBooks = state.books.where((b) => b.hasAudio).toList();

    Book? continueBook;
    DateTime? latest;
    for (final book in audioBooks) {
      final ap = state.audioProgressFor(book.id);
      if (ap == null) continue;
      if (latest == null || ap.updatedAt.isAfter(latest)) {
        latest = ap.updatedAt;
        continueBook = book;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('الاستماع')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment<String>(
                    value: 'books',
                    label: Text('كتب صوتية'),
                    icon: Icon(Icons.headphones_rounded, size: 18),
                  ),
                  ButtonSegment<String>(
                    value: 'podcasts',
                    label: Text('بودكاست'),
                    icon: Icon(Icons.podcasts_rounded, size: 18),
                  ),
                ],
                selected: {_tab},
                onSelectionChanged: (selection) {
                  setState(() => _tab = selection.first);
                },
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  textStyle: const WidgetStatePropertyAll(
                    TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                  ),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: _tab == 'books'
                ? _buildBooks(context, state, audioBooks, continueBook)
                : _buildPodcasts(context, state),
          ),
        ],
      ),
    );
  }

  Widget _buildBooks(
    BuildContext context,
    LibraryState state,
    List<Book> audioBooks,
    Book? continueBook,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
      children: [
        if (continueBook != null) ...[
          const SizedBox(height: 4),
          _ContinueListeningCard(
            book: continueBook,
            state: state,
            onTap: () => _openPlayer(context, continueBook),
          ),
          const SizedBox(height: 20),
        ],
        SectionHeader(
          title: 'كتب صوتية كاملة',
          subtitle: '${audioBooks.length} كتابًا بصوت راقٍ، استمع إليها دون اتصال',
        ),
        if (audioBooks.isEmpty)
          const EmptyState(
            icon: Icons.headphones_rounded,
            title: 'لا توجد كتب صوتية بعد',
            message: 'أضف كتابًا من المكتبة أو أضف كتابك الخاص ليظهر هنا.',
          ),
        for (final book in audioBooks)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _openPlayer(context, book),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      BookCover(
                        title: book.title,
                        author: book.author,
                        paletteIndex: book.palette,
                        category: book.category,
                        width: 68,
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
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(fontSize: 13),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 10,
                              runSpacing: 4,
                              children: [
                                MetaText(
                                  icon: Icons.headphones_rounded,
                                  label: '${book.audioMinutes} دقيقة',
                                  color: scheme.primary,
                                ),
                                MetaText(
                                  icon: Icons.menu_book_rounded,
                                  label: '${book.chapters.length} فصول',
                                ),
                                MetaText(
                                  icon: Icons.star_rounded,
                                  label: book.rating.toStringAsFixed(1),
                                ),
                              ],
                            ),
                            if (state.audioFraction(book) > 0.005) ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: ThinProgress(
                                      value: state.audioFraction(book),
                                      height: 4,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${(state.audioFraction(book) * 100).round()}%',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: scheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: 'استمع الآن',
                        onPressed: () => _openPlayer(context, book),
                        icon: const Icon(Icons.play_arrow_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPodcasts(BuildContext context, LibraryState state) {
    final podcasts = state.podcasts;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
      children: [
        SectionHeader(
          title: 'بودكاست عربي',
          subtitle: '${podcasts.length} برامج ثقافية وأدبية وفكرية',
        ),
        for (final podcast in podcasts)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: PodcastCard(
              podcast: podcast,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PodcastDetailScreen(podcast: podcast),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ContinueListeningCard extends StatelessWidget {
  const _ContinueListeningCard({
    required this.book,
    required this.state,
    required this.onTap,
  });

  final Book book;
  final LibraryState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fraction = state.audioFraction(book);
    final ap = state.audioProgressFor(book.id);
    final trackNumber = ((ap?.trackIndex ?? 0) + 1)
        .clamp(1, book.chapters.length);

    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              BookCover(
                title: book.title,
                author: book.author,
                paletteIndex: book.palette,
                category: book.category,
                width: 76,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.graphic_eq_rounded,
                            size: 16, color: scheme.primary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'متابعة الاستماع',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'الفصل $trackNumber من ${book.chapters.length} • ${book.narrator ?? book.author}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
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
                      icon: const Icon(Icons.play_arrow_rounded, size: 20),
                      label: const Text('أكمل الاستماع'),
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
