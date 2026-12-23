import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/books.dart';
import '../models/book.dart';

class LibraryController extends ChangeNotifier {
  LibraryController({List<Book>? books}) : books = books ?? kBooks;

  final List<Book> books;

  final Set<String> _downloadedIds = <String>{};
  final Map<String, double> _downloadProgress = <String, double>{};
  final Map<String, Timer> _downloadTimers = <String, Timer>{};
  final Map<String, double> _readingProgress = <String, double>{};
  String? _lastReadId;
  bool _disposed = false;

  bool get isDisposed => _disposed;

  Book? get lastReadBook {
    final id = _lastReadId;
    if (id == null) {
      return null;
    }
    for (final book in books) {
      if (book.id == id) {
        return book;
      }
    }
    return null;
  }

  List<Book> get downloadingBooks {
    return books.where((book) => isDownloading(book.id)).toList(growable: false);
  }

  List<Book> get downloadedBooks {
    return books.where((book) => isDownloaded(book.id)).toList(growable: false);
  }

  bool isDownloaded(String id) => _downloadedIds.contains(id);

  bool isDownloading(String id) => _downloadProgress.containsKey(id);

  double downloadProgressFor(String id) => _downloadProgress[id] ?? 0;

  double readingProgressFor(String id) => _readingProgress[id] ?? 0;

  bool isFinished(String id) => readingProgressFor(id) >= 0.995;

  void startDownload(Book book) {
    if (_disposed || isDownloaded(book.id) || isDownloading(book.id)) {
      return;
    }
    _downloadProgress[book.id] = 0;
    _downloadTimers[book.id] = Timer.periodic(
      const Duration(milliseconds: 140),
      (timer) {
        final current = _downloadProgress[book.id];
        if (current == null) {
          timer.cancel();
          _downloadTimers.remove(book.id);
          return;
        }
        final next = current + 0.125;
        if (next >= 0.999) {
          timer.cancel();
          _downloadTimers.remove(book.id);
          _downloadProgress.remove(book.id);
          _downloadedIds.add(book.id);
        } else {
          _downloadProgress[book.id] = next;
        }
        _safeNotify();
      },
    );
    _safeNotify();
  }

  void cancelDownload(String id) {
    _downloadTimers.remove(id)?.cancel();
    if (_downloadProgress.remove(id) != null) {
      _safeNotify();
    }
  }

  void removeDownload(String id) {
    _downloadTimers.remove(id)?.cancel();
    final wasDownloading = _downloadProgress.remove(id) != null;
    final wasDownloaded = _downloadedIds.remove(id);
    if (wasDownloading || wasDownloaded) {
      _safeNotify();
    }
  }

  void openBook(String id) {
    final changed = _lastReadId != id;
    _lastReadId = id;
    if (isFinished(id)) {
      final hadProgress = _readingProgress.remove(id) != null;
      if (changed || hadProgress) {
        _safeNotify();
      }
      return;
    }
    if (changed) {
      _safeNotify();
    }
  }

  void updateReadingProgress(String id, double progress) {
    final clamped = progress.clamp(0.0, 1.0).toDouble();
    final previous = _readingProgress[id];
    if (previous != null) {
      if (previous == clamped) {
        return;
      }
      final isBoundary = clamped <= 0.0 || clamped >= 1.0;
      if ((previous - clamped).abs() < 0.015 && !isBoundary) {
        return;
      }
    }
    _readingProgress[id] = clamped;
    _lastReadId = id;
    _safeNotify();
  }

  List<Book> search(String rawQuery) {
    final query = Book.normalize(rawQuery);
    if (query.isEmpty) {
      return const <Book>[];
    }
    final tokens = query.split(' ').where((token) => token.isNotEmpty).toList();
    if (tokens.isEmpty) {
      return const <Book>[];
    }
    return books.where((book) {
      final index = book.searchIndex;
      return tokens.every(index.contains);
    }).toList(growable: false);
  }

  List<Book> filteredBooks(String filter) {
    if (filter == 'الكل') {
      return books;
    }
    if (filter == 'عربية') {
      return books
          .where((book) => book.origin == BookOrigin.arabic)
          .toList(growable: false);
    }
    if (filter == 'عالمية') {
      return books
          .where((book) => book.origin == BookOrigin.world)
          .toList(growable: false);
    }
    return books
        .where((book) => book.genre == filter)
        .toList(growable: false);
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final timer in _downloadTimers.values) {
      timer.cancel();
    }
    _downloadTimers.clear();
    super.dispose();
  }
}
