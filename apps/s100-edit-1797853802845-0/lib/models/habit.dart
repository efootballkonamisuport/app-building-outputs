import 'package:flutter/material.dart';

enum HabitTone { teal, coral, amber, blue, violet }

extension HabitToneStyle on HabitTone {
  String get label => switch (this) {
        HabitTone.teal => 'Teal',
        HabitTone.coral => 'Coral',
        HabitTone.amber => 'Gold',
        HabitTone.blue => 'Blue',
        HabitTone.violet => 'Violet',
      };

  Color colorFor(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return switch (this) {
      HabitTone.teal =>
        isDark ? const Color(0xFF79DCC9) : const Color(0xFF006B5F),
      HabitTone.coral =>
        isDark ? const Color(0xFFFFB4A6) : const Color(0xFF9A4336),
      HabitTone.amber =>
        isDark ? const Color(0xFFF4C95D) : const Color(0xFF745800),
      HabitTone.blue =>
        isDark ? const Color(0xFFA9C7FF) : const Color(0xFF365E9D),
      HabitTone.violet =>
        isDark ? const Color(0xFFD3BCFF) : const Color(0xFF6750A4),
    };
  }
}

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.tone,
  });

  final String id;
  final String name;
  final IconData icon;
  final HabitTone tone;

  Habit copyWith({
    String? name,
    IconData? icon,
    HabitTone? tone,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      tone: tone ?? this.tone,
    );
  }
}

@immutable
class HabitIconOption {
  const HabitIconOption(this.icon, this.label);

  final IconData icon;
  final String label;
}

const List<HabitIconOption> habitIconOptions = <HabitIconOption>[
  HabitIconOption(Icons.water_drop_rounded, 'Water'),
  HabitIconOption(Icons.directions_walk_rounded, 'Walk'),
  HabitIconOption(Icons.menu_book_rounded, 'Read'),
  HabitIconOption(Icons.self_improvement_rounded, 'Meditate'),
  HabitIconOption(Icons.bedtime_rounded, 'Sleep'),
  HabitIconOption(Icons.fitness_center_rounded, 'Train'),
  HabitIconOption(Icons.spa_rounded, 'Rest'),
  HabitIconOption(Icons.brush_rounded, 'Create'),
  HabitIconOption(Icons.music_note_rounded, 'Music'),
  HabitIconOption(Icons.restaurant_rounded, 'Eat well'),
];
