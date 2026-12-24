import 'package:flutter/material.dart';

class Chapter {
  const Chapter({required this.title, required this.content});

  final String title;
  final String content;

  int get wordCount =>
      content.split(RegExp(r'\s+')).where((w) => w.trim().isNotEmpty).length;

  int get readMinutes => (wordCount / 180).ceil().clamp(1, 999);
}

class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.chapters,
    required this.palette,
    this.audioMinutes,
    this.narrator,
    this.rating = 4.7,
    this.featured = false,
    this.userAdded = false,
  });

  final String id;
  final String title;
  final String author;
  final String category;
  final String description;
  final List<Chapter> chapters;
  final int palette;
  final int? audioMinutes;
  final String? narrator;
  final double rating;
  final bool featured;
  final bool userAdded;

  bool get hasAudio => audioMinutes != null && audioMinutes! > 0;
  int get words => chapters.fold(0, (sum, c) => sum + c.wordCount);
  int get pages => (words / 220).ceil().clamp(1, 9999);
  int get readMinutes => (words / 180).ceil().clamp(1, 9999);

  /// Total seconds for each chapter when listened to as an audiobook.
  List<int> get audioTrackSeconds {
    final total = (audioMinutes ?? 0) * 60;
    if (chapters.isEmpty || total <= 0) return const [];
    final each = total ~/ chapters.length;
    final result = List<int>.filled(chapters.length, each);
    result[result.length - 1] = total - each * (chapters.length - 1);
    return result;
  }
}

class PodcastEpisode {
  const PodcastEpisode({
    required this.id,
    required this.title,
    required this.description,
    required this.minutes,
  });

  final String id;
  final String title;
  final String description;
  final int minutes;
}

class Podcast {
  const Podcast({
    required this.id,
    required this.title,
    required this.host,
    required this.tagline,
    required this.description,
    required this.palette,
    required this.episodes,
  });

  final String id;
  final String title;
  final String host;
  final String tagline;
  final String description;
  final int palette;
  final List<PodcastEpisode> episodes;
}

class Shelf {
  Shelf({
    required this.id,
    required this.name,
    List<String>? bookIds,
    this.icon = Icons.collections_bookmark_rounded,
  }) : bookIds = bookIds ?? [];

  final String id;
  String name;
  final List<String> bookIds;
  final IconData icon;
}

class ReadingProgress {
  ReadingProgress({
    required this.chapterIndex,
    required this.scrollFraction,
    this.finished = false,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  int chapterIndex;
  double scrollFraction;
  bool finished;
  DateTime updatedAt;
}

class AudioProgress {
  AudioProgress({
    required this.trackIndex,
    required this.positionSeconds,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  final int trackIndex;
  final double positionSeconds;
  final DateTime updatedAt;
}

class ReaderPreferences {
  ReaderPreferences({
    this.fontSize = 20,
    this.fontFamily = 0,
    this.lineHeight = 1.95,
    this.background = 0,
  });

  double fontSize;
  int fontFamily;
  double lineHeight;
  int background;

  String? get fontFamilyName => switch (fontFamily) {
        1 => 'serif',
        2 => 'sans-serif',
        _ => null,
      };
}

class ReaderBackground {
  const ReaderBackground({
    required this.label,
    required this.background,
    required this.foreground,
    required this.accent,
    required this.muted,
  });

  final String label;
  final Color background;
  final Color foreground;
  final Color accent;
  final Color muted;
}

const List<ReaderBackground> kReaderBackgrounds = [
  ReaderBackground(
    label: 'أسود',
    background: Color(0xFF000000),
    foreground: Color(0xFFF1E8D8),
    accent: Color(0xFFE8B45C),
    muted: Color(0xFF9A9488),
  ),
  ReaderBackground(
    label: 'فحمي',
    background: Color(0xFF141413),
    foreground: Color(0xFFE9E2D4),
    accent: Color(0xFFDDB072),
    muted: Color(0xFF9B9488),
  ),
  ReaderBackground(
    label: 'ورقي',
    background: Color(0xFFF4ECDC),
    foreground: Color(0xFF2A2318),
    accent: Color(0xFF8A5A00),
    muted: Color(0xFF6E6455),
  ),
];

/// Splits a pasted book text into chapters. A line starting with `#` begins a
/// new chapter; everything else becomes paragraphs of the current chapter.
List<Chapter> chaptersFromPlainText(String raw) {
  final lines = raw.replaceAll('\r\n', '\n').split('\n');
  final chapters = <Chapter>[];
  String? currentTitle;
  final buffer = <String>[];

  void flush() {
    final text = buffer.join('\n').trim();
    if (text.isNotEmpty || currentTitle != null) {
      final title = (currentTitle == null || currentTitle!.trim().isEmpty)
          ? 'الفصل ${chapters.length + 1}'
          : currentTitle!.trim();
      chapters.add(Chapter(title: title, content: text.isEmpty ? title : text));
    }
    buffer.clear();
  }

  for (final line in lines) {
    final trimmed = line.trim();
    if (trimmed.startsWith('#')) {
      flush();
      currentTitle = trimmed.replaceFirst(RegExp(r'^#+\s*'), '');
    } else {
      buffer.add(line);
    }
  }
  flush();

  if (chapters.isEmpty) {
    return const [
      Chapter(title: 'الفصل الأول', content: '...'),
    ];
  }
  return chapters;
}
