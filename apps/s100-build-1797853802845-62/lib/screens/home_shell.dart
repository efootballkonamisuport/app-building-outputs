import 'package:flutter/material.dart';

import '../widgets/habit_editor.dart';
import 'habits_screen.dart';
import 'progress_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const List<String> _titles = <String>['Today', 'Habits', 'Progress'];

  void _goTo(int index) {
    if (_index != index) {
      setState(() => _index = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: <Widget>[
          if (_index == 0 || _index == 1)
            IconButton(
              tooltip: 'Add habit',
              onPressed: () => openHabitEditor(context),
              icon: const Icon(Icons.add),
            ),
          if (_index == 2)
            IconButton(
              tooltip: 'Go to today',
              onPressed: () => _goTo(0),
              icon: const Icon(Icons.today_outlined),
            ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          const TodayScreen(),
          const HabitsScreen(),
          ProgressScreen(onOpenToday: () => _goTo(0)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.spa_outlined),
            selectedIcon: Icon(Icons.spa_rounded),
            label: 'Habits',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}
