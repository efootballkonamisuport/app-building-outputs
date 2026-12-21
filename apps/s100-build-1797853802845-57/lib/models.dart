import 'package:flutter/material.dart';

enum HabitIcon {
  water(Icons.water_drop_rounded, 'Water'),
  walk(Icons.directions_walk_rounded, 'Walk'),
  read(Icons.menu_book_rounded, 'Read'),
  calm(Icons.self_improvement_rounded, 'Calm'),
  sleep(Icons.bedtime_rounded, 'Sleep'),
  stretch(Icons.accessibility_new_rounded, 'Stretch'),
  journal(Icons.edit_note_rounded, 'Journal'),
  focus(Icons.center_focus_strong_rounded, 'Focus');

  const HabitIcon(this.icon, this.label);

  final IconData icon;
  final String label;
}

enum HabitAccent {
  teal('Teal', Color(0xFF00796B), Color(0xFF6FDBC8)),
  blue('Blue', Color(0xFF2F66C8), Color(0xFFA9C7FF)),
  amber('Amber', Color(0xFF8A5A00), Color(0xFFFFC46B)),
  rose('Rose', Color(0xFFB23A5E), Color(0xFFFFB1C5)),
  violet('Violet', Color(0xFF6B4FC2), Color(0xFFC9B8FF)),
  orange('Orange', Color(0xFFA34A00), Color(0xFFFFB68A));

  const HabitAccent(this.label, this._light, this._dark);

  final String label;
  final Color _light;
  final Color _dark;

  Color colorFor(Brightness brightness) =>
      brightness == Brightness.light ? _light : _dark;

  Color containerFor(Brightness brightness) {
    final color = colorFor(brightness);
    return color.withValues(
      alpha: brightness == Brightness.light ? 0.13 : 0.22,
    );
  }

  Color onColorFor(Brightness brightness) =>
      brightness == Brightness.light ? Colors.white : const Color(0xFF10201C);
}

enum HabitSchedule {
  daily('Every day', 'Repeats every day of the week.'),
  weekdays('Weekdays', 'Repeats Monday through Friday.'),
  weekends('Weekends', 'Repeats on Saturday and Sunday.');

  const HabitSchedule(this.label, this.description);

  final String label;
  final String description;

  bool isScheduledOn(DateTime day) {
    switch (this) {
      case HabitSchedule.daily:
        return true;
      case HabitSchedule.weekdays:
        return day.weekday <= DateTime.friday;
      case HabitSchedule.weekends:
        return day.weekday >= DateTime.saturday;
    }
  }
}

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.accent,
    required this.schedule,
  });

  final String id;
  final String name;
  final HabitIcon icon;
  final HabitAccent accent;
  final HabitSchedule schedule;

  Habit copyWith({
    String? name,
    HabitIcon? icon,
    HabitAccent? accent,
    HabitSchedule? schedule,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      accent: accent ?? this.accent,
      schedule: schedule ?? this.schedule,
    );
  }
}

@immutable
class DaySummary {
  const DaySummary({
    required this.date,
    required this.completed,
    required this.scheduled,
  });

  final DateTime date;
  final int completed;
  final int scheduled;

  double get rate => scheduled == 0 ? 0 : completed / scheduled;
}

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

String dateKey(DateTime value) {
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '${value.year.toString().padLeft(4, '0')}-$month-$day';
}

const List<String> _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdayShortNames = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _monthNames = [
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

String weekdayName(DateTime date) => _weekdayNames[date.weekday - 1];

String weekdayShort(DateTime date) => _weekdayShortNames[date.weekday - 1];

String formatFullDate(DateTime date) =>
    '${weekdayName(date)}, ${_monthNames[date.month - 1]} ${date.day}';

String pluralize(int count, String singular, [String? plural]) {
  final word = count == 1 ? singular : (plural ?? '${singular}s');
  return '$count $word';
}
