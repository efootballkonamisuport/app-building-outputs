import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant, Color(0xFFEF5350)),
  transport('Transport', Icons.directions_car_filled, Color(0xFF42A5F5)),
  shopping('Shopping', Icons.shopping_bag, Color(0xFFAB47BC)),
  bills('Bills', Icons.receipt_long, Color(0xFFFFA726)),
  entertainment('Entertainment', Icons.movie, Color(0xFF66BB6A)),
  health('Health', Icons.favorite, Color(0xFF26C6DA)),
  other('Other', Icons.category, Color(0xFF8D6E63));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
}

const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatExpenseDate(DateTime date) {
  return '${_monthNames[date.month - 1]} ${date.day}, ${date.year}';
}

String formatMoney(double value) => '\$${value.toStringAsFixed(2)}';
