import 'package:flutter/foundation.dart';

enum CounterKind { person, event }

enum CountingMode { since, until }

DateTime dateOnly(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}

int calendarDaysBetween(DateTime from, DateTime to) {
  final start = DateTime.utc(from.year, from.month, from.day);
  final end = DateTime.utc(to.year, to.month, to.day);
  return end.difference(start).inDays;
}

@immutable
class DayCounter {
  const DayCounter({
    required this.id,
    required this.title,
    required this.kind,
    required this.mode,
    required this.anchorDate,
    required this.emoji,
    required this.accent,
    required this.createdAt,
    this.note = '',
  });

  final String id;
  final String title;
  final CounterKind kind;
  final CountingMode mode;
  final DateTime anchorDate;
  final String emoji;
  final int accent;
  final DateTime createdAt;
  final String note;

  int daysOn(DateTime now) {
    final today = dateOnly(now);
    final anchor = dateOnly(anchorDate);
    final difference = mode == CountingMode.since
        ? calendarDaysBetween(anchor, today)
        : calendarDaysBetween(today, anchor);
    return difference < 0 ? 0 : difference;
  }

  bool targetPassedOn(DateTime now) {
    if (mode != CountingMode.until) return false;
    return calendarDaysBetween(dateOnly(now), dateOnly(anchorDate)) < 0;
  }

  DayCounter copyWith({
    String? title,
    CounterKind? kind,
    CountingMode? mode,
    DateTime? anchorDate,
    String? emoji,
    int? accent,
    DateTime? createdAt,
    String? note,
  }) {
    return DayCounter(
      id: id,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      mode: mode ?? this.mode,
      anchorDate: anchorDate ?? this.anchorDate,
      emoji: emoji ?? this.emoji,
      accent: accent ?? this.accent,
      createdAt: createdAt ?? this.createdAt,
      note: note ?? this.note,
    );
  }
}
