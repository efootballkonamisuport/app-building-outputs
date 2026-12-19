import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.archived = false,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  bool archived;
}

class HabitIconChoice {
  const HabitIconChoice(this.icon, this.label);

  final IconData icon;
  final String label;
}

class HabitColorChoice {
  const HabitColorChoice(this.color, this.label);

  final Color color;
  final String label;
}

const List<HabitIconChoice> habitIconChoices = <HabitIconChoice>[
  HabitIconChoice(Icons.local_drink_outlined, 'Hydrate'),
  HabitIconChoice(Icons.fitness_center, 'Move'),
  HabitIconChoice(Icons.menu_book_outlined, 'Read'),
  HabitIconChoice(Icons.bedtime_outlined, 'Sleep'),
  HabitIconChoice(Icons.self_improvement, 'Mindfulness'),
  HabitIconChoice(Icons.directions_walk, 'Walk'),
  HabitIconChoice(Icons.brush_outlined, 'Create'),
  HabitIconChoice(Icons.spa_outlined, 'Relax'),
];

const List<HabitColorChoice> habitColorChoices = <HabitColorChoice>[
  HabitColorChoice(Color(0xFF00796B), 'Teal'),
  HabitColorChoice(Color(0xFF1976D2), 'Blue'),
  HabitColorChoice(Color(0xFF303F9F), 'Indigo'),
  HabitColorChoice(Color(0xFF388E3C), 'Green'),
  HabitColorChoice(Color(0xFFE64A19), 'Orange'),
  HabitColorChoice(Color(0xFFC2185B), 'Rose'),
  HabitColorChoice(Color(0xFF7B1FA2), 'Purple'),
  HabitColorChoice(Color(0xFF5D4037), 'Brown'),
];
