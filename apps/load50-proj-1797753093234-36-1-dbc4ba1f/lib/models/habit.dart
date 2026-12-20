import 'package:flutter/material.dart';

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime addCalendarDays(DateTime day, int offset) =>
    DateTime(day.year, day.month, day.day + offset);

String dayKey(DateTime day) {
  final year = day.year.toString().padLeft(4, '0');
  final month = day.month.toString().padLeft(2, '0');
  final date = day.day.toString().padLeft(2, '0');
  return '$year-$month-$date';
}

const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _narrowWeekdays = <String>[
  'Mo',
  'Tu',
  'We',
  'Th',
  'Fr',
  'Sa',
  'Su',
];

String fullDateLabel(DateTime day) =>
    '${_weekdayNames[day.weekday - 1]}, ${_monthNames[day.month - 1]} ${day.day}';

String weekdayLabel(DateTime day) => _weekdayNames[day.weekday - 1];

String narrowWeekdayLabel(DateTime day) => _narrowWeekdays[day.weekday - 1];

enum HabitIcon {
  water(Icons.water_drop_outlined, 'Water'),
  stretch(Icons.self_improvement_rounded, 'Stretch'),
  walk(Icons.directions_walk_rounded, 'Walk'),
  read(Icons.menu_book_rounded, 'Read'),
  strength(Icons.fitness_center_rounded, 'Strength'),
  meal(Icons.restaurant_rounded, 'Meal'),
  sleep(Icons.bedtime_rounded, 'Sleep'),
  journal(Icons.edit_note_rounded, 'Journal'),
  focus(Icons.center_focus_strong_rounded, 'Focus'),
  tidy(Icons.cleaning_services_rounded, 'Tidy');

  const HabitIcon(this.icon, this.label);

  final IconData icon;
  final String label;
}

enum HabitPeriod {
  morning('Morning', Icons.wb_twilight_rounded),
  afternoon('Afternoon', Icons.light_mode_outlined),
  evening('Evening', Icons.bedtime_outlined),
  anytime('Anytime', Icons.schedule_rounded);

  const HabitPeriod(this.label, this.icon);

  final String label;
  final IconData icon;
}

enum HabitAccent {
  leaf(
    'Leaf',
    Color(0xFF3C6939),
    Color(0xFFBCF0B4),
    Color(0xFF245024),
    Color(0xFF245024),
    Color(0xFFBCF0B4),
    Color(0xFFA1D39A),
  ),
  blue(
    'Blue',
    Color(0xFF405F90),
    Color(0xFFD6E3FF),
    Color(0xFF274777),
    Color(0xFF274777),
    Color(0xFFD6E3FF),
    Color(0xFFA9C7FF),
  ),
  violet(
    'Violet',
    Color(0xFF65558F),
    Color(0xFFE9DDFF),
    Color(0xFF4D3D75),
    Color(0xFF4D3D75),
    Color(0xFFE9DDFF),
    Color(0xFFCFBDFE),
  ),
  amber(
    'Amber',
    Color(0xFF89511F),
    Color(0xFFFFDCC4),
    Color(0xFF6C3A08),
    Color(0xFF6C3A08),
    Color(0xFFFFDCC4),
    Color(0xFFFFB780),
  ),
  rose(
    'Rose',
    Color(0xFF8E4959),
    Color(0xFFFFD9DF),
    Color(0xFF713341),
    Color(0xFF713341),
    Color(0xFFFFD9DF),
    Color(0xFFFFB1C0),
  );

  const HabitAccent(
    this.label,
    this.lightMarker,
    this.lightContainer,
    this.lightOnContainer,
    this.darkContainer,
    this.darkOnContainer,
    this.darkMarker,
  );

  final String label;
  final Color lightMarker;
  final Color lightContainer;
  final Color lightOnContainer;
  final Color darkContainer;
  final Color darkOnContainer;
  final Color darkMarker;

  Color container(Brightness brightness) =>
      brightness == Brightness.light ? lightContainer : darkContainer;

  Color onContainer(Brightness brightness) =>
      brightness == Brightness.light ? lightOnContainer : darkOnContainer;

  Color marker(Brightness brightness) =>
      brightness == Brightness.light ? lightMarker : darkMarker;
}

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.accent,
    required this.period,
    required this.createdAt,
    this.completedDateKeys = const <String>{},
  });

  final String id;
  final String name;
  final HabitIcon icon;
  final HabitAccent accent;
  final HabitPeriod period;
  final DateTime createdAt;
  final Set<String> completedDateKeys;

  bool isCompletedOn(DateTime day) => completedDateKeys.contains(dayKey(day));

  Habit copyWith({
    String? name,
    HabitIcon? icon,
    HabitAccent? accent,
    HabitPeriod? period,
    Set<String>? completedDateKeys,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      accent: accent ?? this.accent,
      period: period ?? this.period,
      createdAt: createdAt,
      completedDateKeys: completedDateKeys ?? this.completedDateKeys,
    );
  }
}
