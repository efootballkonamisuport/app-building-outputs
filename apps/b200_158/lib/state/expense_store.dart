import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    _seed();
  }

  final List<Expense> _expenses = <Expense>[];
  ExpenseCategory? _filter;
  int _nextId = 1;

  ExpenseCategory? get filter => _filter;

  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);

  List<Expense> get filteredExpenses {
    final List<Expense> list = _filter == null
        ? List<Expense>.of(_expenses)
        : _expenses.where((Expense e) => e.category == _filter).toList();
    list.sort((Expense a, Expense b) => b.date.compareTo(a.date));
    return list;
  }

  int get count => _expenses.length;

  double get total =>
      _expenses.fold<double>(0, (double sum, Expense e) => sum + e.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final Map<ExpenseCategory, double> totals = <ExpenseCategory, double>{};
    for (final Expense expense in _expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  ExpenseCategory? get topCategory {
    ExpenseCategory? top;
    double max = 0;
    totalsByCategory.forEach((ExpenseCategory category, double amount) {
      if (amount > max) {
        max = amount;
        top = category;
      }
    });
    return top;
  }

  void addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
  }) {
    _expenses.add(
      Expense(
        id: 'expense-${_nextId++}',
        title: title.trim(),
        amount: amount,
        category: category,
        date: date,
      ),
    );
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((Expense expense) => expense.id == id);
    notifyListeners();
  }

  void setFilter(ExpenseCategory? category) {
    if (_filter == category) {
      return;
    }
    _filter = category;
    notifyListeners();
  }

  void _seed() {
    final DateTime now = DateTime.now();
    final List<Expense> samples = <Expense>[
      Expense(
        id: 'sample-1',
        title: 'Weekly groceries',
        amount: 54.20,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'sample-2',
        title: 'Bus pass',
        amount: 18.75,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'sample-3',
        title: 'Streaming subscription',
        amount: 12.99,
        category: ExpenseCategory.entertainment,
        date: now.subtract(const Duration(days: 4)),
      ),
      Expense(
        id: 'sample-4',
        title: 'Electricity bill',
        amount: 63.40,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 6)),
      ),
      Expense(
        id: 'sample-5',
        title: 'Running shoes',
        amount: 89.90,
        category: ExpenseCategory.shopping,
        date: now.subtract(const Duration(days: 9)),
      ),
    ];
    _expenses.addAll(samples);
    _nextId = samples.length + 1;
  }
}
