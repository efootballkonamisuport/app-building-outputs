import 'package:flutter/material.dart';

@immutable
class NoteCategory {
  const NoteCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.lightColor,
    required this.darkColor,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color lightColor;
  final Color darkColor;

  Color colorFor(Brightness brightness) {
    return brightness == Brightness.dark ? darkColor : lightColor;
  }
}

const List<NoteCategory> kCategories = <NoteCategory>[
  NoteCategory(
    id: 'math',
    label: 'رياضيات',
    icon: Icons.calculate_rounded,
    lightColor: Color(0xFF4453C4),
    darkColor: Color(0xFFA3AEFF),
  ),
  NoteCategory(
    id: 'physics',
    label: 'فيزياء',
    icon: Icons.science_rounded,
    lightColor: Color(0xFF1D6F91),
    darkColor: Color(0xFF7FD0F2),
  ),
  NoteCategory(
    id: 'biology',
    label: 'أحياء',
    icon: Icons.biotech_rounded,
    lightColor: Color(0xFF2A7A4B),
    darkColor: Color(0xFF7DD8A4),
  ),
  NoteCategory(
    id: 'arabic',
    label: 'لغة عربية',
    icon: Icons.menu_book_rounded,
    lightColor: Color(0xFFA53A5E),
    darkColor: Color(0xFFF29AB8),
  ),
  NoteCategory(
    id: 'history',
    label: 'تاريخ',
    icon: Icons.account_balance_rounded,
    lightColor: Color(0xFF84541F),
    darkColor: Color(0xFFDDB07A),
  ),
  NoteCategory(
    id: 'other',
    label: 'أخرى',
    icon: Icons.layers_rounded,
    lightColor: Color(0xFF58616E),
    darkColor: Color(0xFFB4C0CF),
  ),
];

NoteCategory categoryById(String id) {
  for (final category in kCategories) {
    if (category.id == id) return category;
  }
  return kCategories.last;
}

@immutable
class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.categoryId,
    required this.pinned,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String body;
  final String categoryId;
  final bool pinned;
  final DateTime createdAt;
  final DateTime updatedAt;

  Note copyWith({
    String? title,
    String? body,
    String? categoryId,
    bool? pinned,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      categoryId: categoryId ?? this.categoryId,
      pinned: pinned ?? this.pinned,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
