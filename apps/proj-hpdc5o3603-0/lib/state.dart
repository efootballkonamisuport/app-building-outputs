import 'package:flutter/material.dart';

import 'data/books.dart';
import 'models.dart';

class LibraryScope extends InheritedNotifier<LibraryState> {
  const LibraryScope({
    super.key,
    required LibraryState state,
    required super.child,
  }) : super(notifier: state);

  /// Subscribes the caller to library changes.
  static LibraryState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LibraryScope>();
    assert(scope != null, 'LibraryScope is missing above this widget');
    return scope!.notifier!;
  }

  /// Reads the state without subscribing (safe in callbacks and initState).
  static LibraryState read(BuildContext context) {
    final element =
        context.getElementForInheritedWidgetOfExactType<LibraryScope>();
    final scope = element?.widget as LibraryScope?;
    return scope!.notifier!;
  }
}

String normalizeArabic(String input) {
  var s = input.trim().toLowerCase();
  s = s.replaceAll(RegExp(r'[\u064B-\u0652\u0670\u0640\u06D6-\u06ED]'), '');
  s = s
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي');
  s = s.replaceAll(RegExp(r'\s+'), ' ');
  return s;
}

class LibraryState extends ChangeNotifier {
  LibraryState({
    List<Book>? books,
    List<Podcast>? podcasts,
    bool seedDemoState = true,
  })  : _books = [...?books ?? catalogBooks],
        podcasts = [...?podcasts ?? catalogPodcasts] {
    if (seedDemoState) _seedDemoState();
  }

  final List<Book> _books;
  final List<Podcast> podcasts;

  final Set<String> _favorites = <String>{};
  final List<Shelf> shelves = <Shelf>[];
  final Map<String, ReadingProgress> _progress =
      <String, ReadingProgress>{};
  final Map<String, AudioProgress> _audioProgress = <String, AudioProgress>{};
  final Map<String, AudioProgress> _episodeProgress =
      <String, AudioProgress>{};
  final Set<String> _completedEpisodes = <String>{};
  final ReaderPreferences reader = ReaderPreferences();

  int _shelfCounter = 0;
  int _bookCounter = 0;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _seedDemoState() {
    shelves.add(Shelf(
      id: 'shelf-classics',
      name: 'رف الكلاسيكيات',
      bookIds: ['kalila', 'layla', 'diwan'],
      icon: Icons.auto_stories_rounded,
    ));
    _shelfCounter = 1;
    _progress['askandariya'] = ReadingProgress(
      chapterIndex: 0,
      scrollFraction: 0.38,
      updatedAt: DateTime.now().subtract(const Duration(hours: 3)),
    );
  }

  // ---------------------------------------------------------------- books
  List<Book> get books => List.unmodifiable(_books);

  Book? bookById(String id) {
    for (final b in _books) {
      if (b.id == id) return b;
    }
    return null;
  }

  List<String> get categories {
    final present = _books.map((b) => b.category).toSet();
    final ordered = <String>[];
    for (final c in kCategoryOrder) {
      if (present.contains(c)) ordered.add(c);
    }
    for (final c in present) {
      if (!ordered.contains(c)) ordered.add(c);
    }
    return ordered;
  }

  Book? get lastReadBook {
    final entries = _progress.entries
        .where((e) => !e.value.finished && e.value.chapterIndex >= 0)
        .toList()
      ..sort((a, b) => b.value.updatedAt.compareTo(a.value.updatedAt));
    for (final e in entries) {
      final book = bookById(e.key);
      if (book != null) return book;
    }
    return null;
  }

  /// Overall reading progress for a book, from 0 to 1.
  double readingFraction(Book book) {
    final p = _progress[book.id];
    if (p == null) return 0;
    if (p.finished) return 1;
    final raw = (p.chapterIndex + p.scrollFraction.clamp(0.0, 1.0)) /
        book.chapters.length;
    return raw.clamp(0.0, 1.0);
  }

  ReadingProgress? progressFor(String bookId) => _progress[bookId];

  bool isFavorite(String bookId) => _favorites.contains(bookId);

  List<Book> get favoriteBooks =>
      _books.where((b) => _favorites.contains(b.id)).toList();

  List<Book> get completedBooks =>
      _books.where((b) => _progress[b.id]?.finished ?? false).toList();

  void toggleFavorite(String bookId) {
    if (!_favorites.add(bookId)) _favorites.remove(bookId);
    notifyListeners();
  }

  /// Saves the current reading position. Finished books stay finished.
  void saveReading(String bookId, int chapterIndex, double scrollFraction) {
    if (_disposed) return;
    final existing = _progress[bookId];
    if (existing != null && existing.finished) return;
    final book = bookById(bookId);
    if (book == null) return;
    final idx = chapterIndex.clamp(0, book.chapters.length - 1);
    final updated = ReadingProgress(
      chapterIndex: idx,
      scrollFraction: scrollFraction.clamp(0.0, 1.0),
    );
    _progress[bookId] = updated;
    notifyListeners();
  }

  void finishBook(String bookId) {
    final book = bookById(bookId);
    if (book == null) return;
    _progress[bookId] = ReadingProgress(
      chapterIndex: book.chapters.length - 1,
      scrollFraction: 1,
      finished: true,
    );
    notifyListeners();
  }

  void resetBook(String bookId) {
    _progress.remove(bookId);
    notifyListeners();
  }

  /// Splits a pasted text into chapters and adds the book to the library.
  Book addBook({
    required String title,
    required String author,
    required String category,
    required String text,
    String description = '',
  }) {
    _bookCounter += 1;
    final id = 'user-${DateTime.now().microsecondsSinceEpoch}-$_bookCounter';
    final chapters = chaptersFromPlainText(text);
    final trimmedDescription = description.trim();
    final book = Book(
      id: id,
      title: title.trim(),
      author: author.trim().isEmpty ? 'مؤلف مجهول' : author.trim(),
      category: category.trim().isEmpty ? 'روايات' : category.trim(),
      description: trimmedDescription.isEmpty
          ? 'كتابٌ أضفته إلى مكتبتك، وهو متاح للقراءة دون اتصال.'
          : trimmedDescription,
      chapters: chapters,
      palette: _books.length % 14,
      rating: 4.5,
      userAdded: true,
    );
    _books.insert(0, book);
    notifyListeners();
    return book;
  }

  // ---------------------------------------------------------------- search
  List<Book> search(String query) {
    final q = normalizeArabic(query);
    if (q.isEmpty) return const [];
    final scored = <MapEntry<Book, int>>[];
    for (final book in _books) {
      var score = 0;
      final title = normalizeArabic(book.title);
      final author = normalizeArabic(book.author);
      final category = normalizeArabic(book.category);
      final description = normalizeArabic(book.description);
      if (title == q) {
        score += 40;
      } else if (title.startsWith(q)) {
        score += 25;
      } else if (title.contains(q)) {
        score += 18;
      }
      if (author == q) {
        score += 22;
      } else if (author.startsWith(q)) {
        score += 14;
      } else if (author.contains(q)) {
        score += 10;
      }
      if (category.contains(q)) score += 6;
      if (description.contains(q)) score += 3;
      if (score == 0) {
        for (final chapter in book.chapters) {
          if (normalizeArabic(chapter.title).contains(q) ||
              normalizeArabic(chapter.content).contains(q)) {
            score += 1;
            break;
          }
        }
      }
      if (score > 0) scored.add(MapEntry(book, score));
    }
    scored.sort((a, b) {
      final byScore = b.value.compareTo(a.value);
      if (byScore != 0) return byScore;
      return a.key.title.compareTo(b.key.title);
    });
    return [for (final e in scored) e.key];
  }

  // ---------------------------------------------------------------- shelves
  bool shelfContains(String shelfId, String bookId) {
    final shelf = shelfById(shelfId);
    return shelf?.bookIds.contains(bookId) ?? false;
  }

  Shelf? shelfById(String id) {
    for (final s in shelves) {
      if (s.id == id) return s;
    }
    return null;
  }

  Shelf? createShelf(String name, {String? firstBookId}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    _shelfCounter += 1;
    final shelf = Shelf(
      id: 'shelf-$_shelfCounter-${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      icon: _shelfIcons[_shelfCounter % _shelfIcons.length],
    );
    if (firstBookId != null && !shelf.bookIds.contains(firstBookId)) {
      shelf.bookIds.add(firstBookId);
    }
    shelves.add(shelf);
    notifyListeners();
    return shelf;
  }

  static const List<IconData> _shelfIcons = [
    Icons.collections_bookmark_rounded,
    Icons.favorite_rounded,
    Icons.nights_stay_rounded,
    Icons.local_library_rounded,
    Icons.auto_stories_rounded,
    Icons.bookmark_rounded,
  ];

  void renameShelf(String shelfId, String name) {
    final shelf = shelfById(shelfId);
    if (shelf == null || name.trim().isEmpty) return;
    shelf.name = name.trim();
    notifyListeners();
  }

  void deleteShelf(String shelfId) {
    shelves.removeWhere((s) => s.id == shelfId);
    notifyListeners();
  }

  bool addToShelf(String shelfId, String bookId) {
    final shelf = shelfById(shelfId);
    if (shelf == null) return false;
    if (shelf.bookIds.contains(bookId)) return true;
    shelf.bookIds.add(bookId);
    notifyListeners();
    return true;
  }

  void removeFromShelf(String shelfId, String bookId) {
    final shelf = shelfById(shelfId);
    if (shelf == null) return;
    if (shelf.bookIds.remove(bookId)) notifyListeners();
  }

  // ---------------------------------------------------------------- audio
  AudioProgress? audioProgressFor(String bookId) => _audioProgress[bookId];
  AudioProgress? episodeProgressFor(String episodeId) =>
      _episodeProgress[episodeId];

  bool isEpisodeCompleted(String episodeId) =>
      _completedEpisodes.contains(episodeId);

  int completedEpisodesCount(String podcastId) {
    final podcast = podcastById(podcastId);
    if (podcast == null) return 0;
    return podcast.episodes
        .where((e) => _completedEpisodes.contains(e.id))
        .length;
  }

  Podcast? podcastById(String id) {
    for (final p in podcasts) {
      if (p.id == id) return p;
    }
    return null;
  }

  PodcastEpisode? episodeById(String id) {
    for (final p in podcasts) {
      for (final e in p.episodes) {
        if (e.id == id) return e;
      }
    }
    return null;
  }

  void saveAudioProgress(String bookId, int trackIndex, double seconds) {
    if (_disposed) return;
    _audioProgress[bookId] = AudioProgress(
      trackIndex: trackIndex,
      positionSeconds: seconds,
    );
    notifyListeners();
  }

  void saveEpisodeProgress(String episodeId, double seconds) {
    if (_disposed) return;
    _episodeProgress[episodeId] = AudioProgress(
      trackIndex: 0,
      positionSeconds: seconds,
    );
    notifyListeners();
  }

  void completeEpisode(String episodeId) {
    _completedEpisodes.add(episodeId);
    notifyListeners();
  }

  /// Overall listening progress (0..1) for an audiobook.
  double audioFraction(Book book) {
    final ap = _audioProgress[book.id];
    if (ap == null || !book.hasAudio) return 0;
    final durations = book.audioTrackSeconds;
    final total = durations.fold<int>(0, (a, b) => a + b);
    if (total <= 0) return 0;
    final track = ap.trackIndex.clamp(0, durations.length - 1);
    var before = 0;
    for (var i = 0; i < track; i++) {
      before += durations[i];
    }
    final inTrack = ap.positionSeconds.clamp(0.0, durations[track].toDouble());
    return ((before + inTrack) / total).clamp(0.0, 1.0);
  }

  // ---------------------------------------------------------------- reader
  void updateReader({
    double? fontSize,
    int? fontFamily,
    double? lineHeight,
    int? background,
  }) {
    if (fontSize != null) reader.fontSize = fontSize.clamp(15.0, 36.0);
    if (fontFamily != null) reader.fontFamily = fontFamily;
    if (lineHeight != null) reader.lineHeight = lineHeight.clamp(1.5, 2.5);
    if (background != null) {
      reader.background = background.clamp(0, kReaderBackgrounds.length - 1);
    }
    notifyListeners();
  }
}
