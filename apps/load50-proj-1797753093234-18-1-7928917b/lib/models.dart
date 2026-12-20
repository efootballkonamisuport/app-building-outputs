import 'package:flutter/material.dart';

enum HabitTone { primary, secondary, tertiary }

enum HabitIcon { stretch, water, read, walk, meditate, journal, sleep, focus }

extension HabitIconInfo on HabitIcon {
  String get label => switch (this) {
        HabitIcon.stretch => 'Stretch',
        HabitIcon.water => 'Water',
        HabitIcon.read => 'Read',
        HabitIcon.walk => 'Walk',
        HabitIcon.meditate => 'Meditate',
        HabitIcon.journal => 'Journal',
        HabitIcon.sleep => 'Sleep',
        HabitIcon.focus => 'Focus',
      };

  IconData get iconData => switch (this) {
        HabitIcon.stretch => Icons.self_improvement_rounded,
        HabitIcon.water => Icons.water_drop_rounded,
        HabitIcon.read => Icons.menu_book_rounded,
        HabitIcon.walk => Icons.directions_walk_rounded,
        HabitIcon.meditate => Icons.spa_rounded,
        HabitIcon.journal => Icons.edit_note_rounded,
        HabitIcon.sleep => Icons.bedtime_rounded,
        HabitIcon.focus => Icons.center_focus_strong_rounded,
      };
}

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.cue,
    required this.icon,
    required this.tone,
  });

  final String id;
  final String name;
  final String cue;
  final HabitIcon icon;
  final HabitTone tone;

  Habit copyWith({
    String? name,
    String? cue,
    HabitIcon? icon,
    HabitTone? tone,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      cue: cue ?? this.cue,
      icon: icon ?? this.icon,
      tone: tone ?? this.tone,
    );
  }
}
