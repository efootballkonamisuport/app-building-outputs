import 'package:flutter/material.dart';

enum DayPart { morning, afternoon, evening }

extension DayPartInfo on DayPart {
  String get label {
    switch (this) {
      case DayPart.morning:
        return 'Morning';
      case DayPart.afternoon:
        return 'Afternoon';
      case DayPart.evening:
        return 'Evening';
    }
  }

  IconData get icon {
    switch (this) {
      case DayPart.morning:
        return Icons.wb_twilight_rounded;
      case DayPart.afternoon:
        return Icons.wb_sunny_rounded;
      case DayPart.evening:
        return Icons.bedtime_rounded;
    }
  }
}

class HabitAccent {
  const HabitAccent(this.seed, this.label);

  final Color seed;
  final String label;
}

const List<HabitAccent> habitAccents = <HabitAccent>[
  HabitAccent(Color(0xFF00796B), 'Teal'),
  HabitAccent(Color(0xFF3949AB), 'Indigo'),
  HabitAccent(Color(0xFFE07A1F), 'Amber'),
  HabitAccent(Color(0xFFD81B60), 'Rose'),
  HabitAccent(Color(0xFF8E24AA), 'Plum'),
];

const List<String> habitEmojis = <String>[
  '💧',
  '📖',
  '🧘',
  '🏃',
  '🥗',
  '😴',
  '✍️',
  '🎸',
  '🧹',
  '💊',
  '🌱',
  '☀️',
];

const List<String> habitEmojiLabels = <String>[
  'Water',
  'Reading',
  'Meditation',
  'Running',
  'Salad',
  'Sleep',
  'Writing',
  'Music',
  'Cleaning',
  'Medicine',
  'Plant',
  'Sunshine',
];

const Map<int, String> weekdayShortNames = <int, String>{
  DateTime.monday: 'Mon',
  DateTime.tuesday: 'Tue',
  DateTime.wednesday: 'Wed',
  DateTime.thursday: 'Thu',
  DateTime.friday: 'Fri',
  DateTime.saturday: 'Sat',
  DateTime.sunday: 'Sun',
};

const Map<int, String> weekdayInitials = <int, String>{
  DateTime.monday: 'M',
  DateTime.tuesday: 'T',
  DateTime.wednesday: 'W',
  DateTime.thursday: 'T',
  DateTime.friday: 'F',
  DateTime.saturday: 'S',
  DateTime.sunday: 'S',
};

const Set<int> allWeekdays = <int>{
  DateTime.monday,
  DateTime.tuesday,
  DateTime.wednesday,
  DateTime.thursday,
  DateTime.friday,
  DateTime.saturday,
  DateTime.sunday,
};

const Set<int> weekdaySchedule = <int>{
  DateTime.monday,
  DateTime.tuesday,
  DateTime.wednesday,
  DateTime.thursday,
  DateTime.friday,
};

const Set<int> weekendSchedule = <int>{
  DateTime.saturday,
  DateTime.sunday,
};

String describeSchedule(Set<int> days) {
  if (days.length == allWeekdays.length && allWeekdays.every(days.contains)) {
    return 'Every day';
  }
  if (days.length == weekdaySchedule.length &&
      weekdaySchedule.every(days.contains)) {
    return 'Weekdays';
  }
  if (days.length == weekendSchedule.length &&
      weekendSchedule.every(days.contains)) {
    return 'Weekends';
  }
  final ordered = <int>[
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
    DateTime.saturday,
    DateTime.sunday,
  ].where(days.contains).map((day) => weekdayShortNames[day]!);
  return ordered.isEmpty ? 'No days picked' : ordered.join(', ');
}

@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.accentIndex,
    required Set<int> weekdays,
    required this.dayPart,
    required this.createdAt,
  }) : weekdays = Set<int>.unmodifiable(weekdays);

  final String id;
  final String name;
  final String emoji;
  final int accentIndex;
  final Set<int> weekdays;
  final DayPart dayPart;
  final DateTime createdAt;

  HabitAccent get accent =>
      habitAccents[accentIndex.clamp(0, habitAccents.length - 1)];

  bool isScheduledOn(DateTime date) => weekdays.contains(date.weekday);

  Habit copyWith({
    String? name,
    String? emoji,
    int? accentIndex,
    Set<int>? weekdays,
    DayPart? dayPart,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      accentIndex: accentIndex ?? this.accentIndex,
      weekdays: weekdays ?? this.weekdays,
      dayPart: dayPart ?? this.dayPart,
      createdAt: createdAt,
    );
  }
}
