import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'habit_store.dart';
import 'pages/habits_page.dart';
import 'pages/progress_page.dart';
import 'pages/today_page.dart';

class HabitShell extends StatefulWidget {
  const HabitShell({super.key});

  @override
  State<HabitShell> createState() => _HabitShellState();
}

class _HabitShellState extends State<HabitShell> {
  late final HabitStore _store;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _store = HabitStore();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: [
              TodayPage(store: _store),
              HabitsPage(store: _store),
              ProgressPage(store: _store),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              if (index == _selectedIndex) {
                return;
              }
              HapticFeedback.selectionClick();
              setState(() => _selectedIndex = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.check_circle_outline),
                selectedIcon: Icon(Icons.check_circle),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.spa_outlined),
                selectedIcon: Icon(Icons.spa),
                label: 'Habits',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart),
                label: 'Progress',
              ),
            ],
          ),
        );
      },
    );
  }
}
