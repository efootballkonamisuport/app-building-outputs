import 'package:flutter/foundation.dart';

DateTime dateOnly(DateTime day) => DateTime(day.year, day.month, day.day);

String dateKey(DateTime day) {
  final month = day.month.toString().padLeft(2, '0');
  final dayOfMonth = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$dayOfMonth';
}

DateTime previousDay(DateTime day) => DateTime(day.year, day.month, day.day - 1);

@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.toneIndex,
    required Set<String> completedDates,
  }) : completedDates = Set.unmodifiable(completedDates);

  final String id;
  final String name;
  final String emoji;
  final int toneIndex;
  final Set<String> completedDates;

  bool isCompletedOn(DateTime day) => completedDates.contains(dateKey(day));

  Habit copyWith({
    String? name,
    String? emoji,
    int? toneIndex,
    Set<String>? completedDates,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      toneIndex: toneIndex ?? this.toneIndex,
      completedDates: completedDates ?? this.completedDates,
    );
  }
}
