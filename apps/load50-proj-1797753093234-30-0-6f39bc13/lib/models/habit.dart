import 'package:flutter/material.dart';

/// The part of the day a habit belongs to.
enum DayPart {
  morning('Morning', Icons.wb_twilight_rounded),
  afternoon('Afternoon', Icons.wb_sunny_rounded),
  evening('Evening', Icons.bedtime_rounded),
  anytime('Anytime', Icons.auto_awesome_rounded);

  const DayPart(this.label, this.icon);

  final String label;
  final IconData icon;
}

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.dayPart,
    required this.tone,
    required this.createdAt,
  });

  final String id;
  final String name;
  final IconData icon;
  final DayPart dayPart;
  final int tone;
  final DateTime createdAt;

  Habit copyWith({
    String? name,
    IconData? icon,
    DayPart? dayPart,
    int? tone,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      dayPart: dayPart ?? this.dayPart,
      tone: tone ?? this.tone,
      createdAt: createdAt,
    );
  }
}

@immutable
class HabitIconOption {
  const HabitIconOption(this.icon, this.label);

  final IconData icon;
  final String label;
}

/// A small, curated set of icons that cover common daily habits.
const List<HabitIconOption> habitIconOptions = [
  HabitIconOption(Icons.water_drop_rounded, 'Hydrate'),
  HabitIconOption(Icons.self_improvement_rounded, 'Meditate'),
  HabitIconOption(Icons.directions_walk_rounded, 'Walk'),
  HabitIconOption(Icons.menu_book_rounded, 'Read'),
  HabitIconOption(Icons.fitness_center_rounded, 'Workout'),
  HabitIconOption(Icons.bed_rounded, 'Sleep'),
  HabitIconOption(Icons.restaurant_rounded, 'Eat well'),
  HabitIconOption(Icons.edit_note_rounded, 'Journal'),
  HabitIconOption(Icons.palette_rounded, 'Create'),
  HabitIconOption(Icons.music_note_rounded, 'Music'),
  HabitIconOption(Icons.savings_rounded, 'Save'),
  HabitIconOption(Icons.spa_rounded, 'Self-care'),
];
