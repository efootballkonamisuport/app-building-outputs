import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_scope.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import 'habits_screen.dart';
import 'insights_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  Future<void> _openAddHabit() async {
    final HabitDraft? draft = await showAddHabitSheet(context);
    if (draft == null || !mounted) return;
    final HabitStore store = HabitScope.read(context);
    store.addHabit(name: draft.name, icon: draft.icon, color: draft.color);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Added "${draft.name}" to your checklist.')),
      );
  }

  void _selectTab(int value) {
    if (value == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          TodayScreen(onAddHabit: _openAddHabit),
          InsightsScreen(onAddHabit: _openAddHabit),
          HabitsScreen(onAddHabit: _openAddHabit),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Insights',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check),
            label: 'Habits',
          ),
        ],
      ),
    );
  }
}
