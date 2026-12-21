import 'package:flutter/material.dart';

class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.icon,
    required this.toneIndex,
    required this.minutes,
  });

  final String id;
  final String title;
  final IconData icon;
  final int toneIndex;
  final int minutes;

  Habit copyWith({
    String? title,
    IconData? icon,
    int? toneIndex,
    int? minutes,
  }) {
    return Habit(
      id: id,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      toneIndex: toneIndex ?? this.toneIndex,
      minutes: minutes ?? this.minutes,
    );
  }
}

class HabitDraft {
  const HabitDraft({
    required this.title,
    required this.icon,
    required this.toneIndex,
    required this.minutes,
  });

  final String title;
  final IconData icon;
  final int toneIndex;
  final int minutes;
}

class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;
}

class HabitIconChoice {
  const HabitIconChoice(this.icon, this.label);

  final IconData icon;
  final String label;
}

const habitIconChoices = <HabitIconChoice>[
  HabitIconChoice(Icons.wb_sunny_rounded, 'Morning light'),
  HabitIconChoice(Icons.self_improvement_rounded, 'Breathing'),
  HabitIconChoice(Icons.directions_walk_rounded, 'Walk'),
  HabitIconChoice(Icons.water_drop_rounded, 'Water'),
  HabitIconChoice(Icons.menu_book_rounded, 'Read'),
  HabitIconChoice(Icons.spa_rounded, 'Self care'),
  HabitIconChoice(Icons.nightlight_round, 'Wind down'),
  HabitIconChoice(Icons.edit_note_rounded, 'Journal'),
  HabitIconChoice(Icons.cleaning_services_rounded, 'Tidy'),
  HabitIconChoice(Icons.music_note_rounded, 'Music'),
  HabitIconChoice(Icons.phone_iphone_rounded, 'Unplug'),
  HabitIconChoice(Icons.favorite_rounded, 'Kindness'),
];
