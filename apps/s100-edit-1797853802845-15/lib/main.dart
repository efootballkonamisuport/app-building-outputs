import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/habits_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/today_screen.dart';
import 'state/habit_tracker_model.dart';
import 'state/tracker_scope.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const Stress15App());
}

class Stress15App extends StatelessWidget {
  const Stress15App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 15',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final HabitTrackerModel _model;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _model = HabitTrackerModel();
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  void _selectDestination(int index) {
    if (index == _selectedIndex) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return TrackerScope(
      notifier: _model,
      child: Scaffold(
        body: IndexedStack(
          index: _selectedIndex,
          children: const [TodayScreen(), HabitsScreen(), ProgressScreen()],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _selectDestination,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.check_circle_outline_rounded),
              selectedIcon: Icon(Icons.check_circle_rounded),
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
      ),
    );
  }
}
