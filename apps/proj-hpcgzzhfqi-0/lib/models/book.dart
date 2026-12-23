import 'package:flutter/material.dart';

enum BookOrigin { arabic, world }

@immutable
class Chapter {
  const Chapter({required this.title, required this.paragraphs});

  final String title;
  final List<String> paragraphs;
}

@immutable
class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.origin,
    required this.genre,
    required this.tagline,
    required this.description,
    required this.coverStart,
    required this.coverEnd,
    required this.icon,
    required this.minutes,
    required this.chapters,
  });

  final String id;
  final String title;
  final String author;
  final BookOrigin origin;
  final String genre;
  final String tagline;
  final String description;
  final Color coverStart;
  final Color coverEnd;
  final IconData icon;
  final int minutes;
  final List<Chapter> chapters;

  String get originLabel => origin == BookOrigin.arabic ? 'عربية' : 'عالمية';

  int get chapterCount => chapters.length;

  String get searchIndex {
    return Book.normalize(
      '$title $author $originLabel $genre $tagline $description',
    );
  }

  static String normalize(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if (_isDiacritic(rune)) {
        continue;
      }
      var character = String.fromCharCode(rune);
      switch (character) {
        case 'أ':
        case 'إ':
        case 'آ':
        case 'ٱ':
          character = 'ا';
        case 'ى':
          character = 'ي';
        case 'ة':
          character = 'ه';
        case 'ؤ':
          character = 'و';
        case 'ئ':
          character = 'ي';
        case 'ـ':
          character = '';
      }
      if (character.isEmpty) {
        continue;
      }
      if (character == ' ' || character == '\n' || character == '\t') {
        buffer.write(' ');
      } else {
        buffer.write(character.toLowerCase());
      }
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static bool _isDiacritic(int rune) {
    return (rune >= 0x064B && rune <= 0x065F) ||
        rune == 0x0670 ||
        (rune >= 0x06D6 && rune <= 0x06ED) ||
        rune == 0x0640;
  }
}
