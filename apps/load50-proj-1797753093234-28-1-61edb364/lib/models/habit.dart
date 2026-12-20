import 'package:flutter/material.dart';

enum DayPart {
  morning('Morning', Icons.wb_twilight_rounded),
  afternoon('Afternoon', Icons.wb_sunny_rounded),
  evening('Evening', Icons.dark_mode_rounded);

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
    required this.part,
  });

  final String id;
  final String name;
  final IconData icon;
  final DayPart part;

  Habit copyWith({String? name, IconData? icon, DayPart? part}) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      part: part ?? this.part,
    );
  }
}

@immutable
class HabitIconOption {
  const HabitIconOption({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

const List<HabitIconOption> habitIconOptions = <HabitIconOption>[
  HabitIconOption(icon: Icons.water_drop_rounded, label: 'Water'),
  HabitIconOption(icon: Icons.directions_walk_rounded, label: 'Walk'),
  HabitIconOption(icon: Icons.menu_book_rounded, label: 'Read'),
  HabitIconOption(icon: Icons.self_improvement_rounded, label: 'Calm'),
  HabitIconOption(icon: Icons.fitness_center_rounded, label: 'Strength'),
  HabitIconOption(icon: Icons.bedtime_rounded, label: 'Sleep'),
  HabitIconOption(icon: Icons.cleaning_services_rounded, label: 'Tidy'),
  HabitIconOption(icon: Icons.brush_rounded, label: 'Create'),
];
