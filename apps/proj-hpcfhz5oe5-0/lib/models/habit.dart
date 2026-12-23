import 'package:flutter/material.dart';

import '../utils/date_helpers.dart';

enum HabitTimeSlot { morning, afternoon, evening, anytime }

extension HabitTimeSlotDetails on HabitTimeSlot {
  String get label => switch (this) {
        HabitTimeSlot.morning => 'صباحاً',
        HabitTimeSlot.afternoon => 'بعد الظهر',
        HabitTimeSlot.evening => 'مساءً',
        HabitTimeSlot.anytime => 'أي وقت',
      };

  IconData get icon => switch (this) {
        HabitTimeSlot.morning => Icons.wb_twilight_rounded,
        HabitTimeSlot.afternoon => Icons.wb_sunny_rounded,
        HabitTimeSlot.evening => Icons.nights_stay_rounded,
        HabitTimeSlot.anytime => Icons.schedule_rounded,
      };
}

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.iconIndex,
    required this.colorIndex,
    required this.timeSlot,
    required this.days,
    required this.createdAt,
  });

  final String id;
  final String name;
  final int iconIndex;
  final int colorIndex;
  final HabitTimeSlot timeSlot;
  final List<int> days;
  final DateTime createdAt;

  Habit copyWith({
    String? id,
    String? name,
    int? iconIndex,
    int? colorIndex,
    HabitTimeSlot? timeSlot,
    List<int>? days,
    DateTime? createdAt,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      iconIndex: iconIndex ?? this.iconIndex,
      colorIndex: colorIndex ?? this.colorIndex,
      timeSlot: timeSlot ?? this.timeSlot,
      days: days ?? this.days,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'iconIndex': iconIndex,
        'colorIndex': colorIndex,
        'timeSlot': timeSlot.name,
        'days': days,
        'createdAt': dateKey(createdAt),
      };

  factory Habit.fromJson(Map<String, dynamic> json) {
    final rawDays = json['days'];
    final parsedDays = <int>{};
    if (rawDays is List) {
      for (final value in rawDays) {
        if (value is num) {
          final day = value.toInt();
          if (day >= DateTime.monday && day <= DateTime.sunday) {
            parsedDays.add(day);
          }
        }
      }
    }
    final slotName = json['timeSlot'];
    final slot = HabitTimeSlot.values.firstWhere(
      (value) => value.name == slotName,
      orElse: () => HabitTimeSlot.anytime,
    );
    final created = json['createdAt'];
    final parsedCreated = created is String ? DateTime.tryParse(created) : null;
    final id = json['id'];
    final name = json['name'];

    return Habit(
      id: id is String && id.isNotEmpty ? id : 'habit-${DateTime.now().microsecondsSinceEpoch}',
      name: name is String ? name : '',
      iconIndex: (json['iconIndex'] as num?)?.toInt() ?? 0,
      colorIndex: (json['colorIndex'] as num?)?.toInt() ?? 0,
      timeSlot: slot,
      days: parsedDays.isEmpty ? const <int>[1, 2, 3, 4, 5, 6, 7] : (parsedDays.toList()..sort()),
      createdAt: dateOnly(parsedCreated ?? DateTime.now()),
    );
  }

  String get scheduleDescription {
    if (days.length == 7) {
      return 'كل يوم';
    }
    if (days.length == 5 &&
        days.contains(DateTime.monday) &&
        days.contains(DateTime.tuesday) &&
        days.contains(DateTime.wednesday) &&
        days.contains(DateTime.thursday) &&
        days.contains(DateTime.friday)) {
      return 'أيام العمل';
    }
    if (days.length == 2 &&
        days.contains(DateTime.saturday) &&
        days.contains(DateTime.sunday)) {
      return 'عطلة نهاية الأسبوع';
    }
    const saturdayFirst = <int>[
      DateTime.saturday,
      DateTime.sunday,
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
    ];
    return saturdayFirst
        .where(days.contains)
        .map(weekdayName)
        .join('، ');
  }
}
