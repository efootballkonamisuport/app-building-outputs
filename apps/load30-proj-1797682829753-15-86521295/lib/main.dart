import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/habits_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/today_screen.dart';
import 'state/habit_store.dart';
import 'theme.dart';
import 'widgets/add_habit_sheet.dart';

void main() {
  runApp(const HabitTrackerApp());
}

class HabitTrackerApp extends StatefulWidget {
  const HabitTrackerApp({super.key});

  @override
  State<HabitTrackerApp> createState() => _HabitTrackerAppState();
}

class _HabitTrackerAppState extends State<HabitTrackerApp> {
  final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load Test 15',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: _RootShell(store: _store),
    );
  }
}

class _RootShell extends StatefulWidget {
  const _RootShell({required this.store});

  final HabitStore store;

  @override
  State<_RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<_RootShell> {
  int _selectedIndex = 0;

  void _openAddHabit() {
    showAddHabitSheet(context, widget.store);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: <Widget>[
          TodayScreen(store: widget.store, onAddHabit: _openAddHabit),
          HabitsScreen(store: widget.store, onAddHabit: _openAddHabit),
          StatsScreen(store: widget.store, onAddHabit: _openAddHabit),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          if (index != _selectedIndex) {
            HapticFeedback.selectionClick();
            setState(() => _selectedIndex = index);
          }
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Habits',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}
