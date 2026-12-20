import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/habit.dart';
import 'screens/habits_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/today_screen.dart';
import 'state/habit_tracker_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/habit_form_sheet.dart';

void main() {
  runApp(const Load30App());
}

class Load30App extends StatefulWidget {
  const Load30App({super.key, this.controller});

  final HabitTrackerController? controller;

  @override
  State<Load30App> createState() => _Load30AppState();
}

class _Load30AppState extends State<Load30App> {
  HabitTrackerController? _ownedController;

  HabitTrackerController get _controller {
    return widget.controller ?? (_ownedController ??= HabitTrackerController());
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load 30-0',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(controller: _controller),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final HabitTrackerController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (index == _selectedIndex) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
  }

  Future<void> _openHabitSheet({Habit? existing}) async {
    HapticFeedback.selectionClick();
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (BuildContext sheetContext) {
        return HabitFormSheet(
          controller: widget.controller,
          existing: existing,
        );
      },
    );
  }

  void _editHabit(Habit habit) {
    _openHabitSheet(existing: habit);
  }

  @override
  Widget build(BuildContext context) {
    final HabitTrackerController controller = widget.controller;
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: <Widget>[
          TodayScreen(
            controller: controller,
            onAddHabit: _openHabitSheet,
          ),
          HabitsScreen(
            controller: controller,
            onAddHabit: _openHabitSheet,
            onEditHabit: _editHabit,
          ),
          InsightsScreen(
            controller: controller,
            onAddHabit: _openHabitSheet,
            onGoToToday: () => _selectTab(0),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today_rounded),
            label: 'Today',
            tooltip: 'Today\u2019s checklist',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check_rounded),
            label: 'Habits',
            tooltip: 'Manage habits',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Insights',
            tooltip: 'Weekly insights',
          ),
        ],
      ),
    );
  }
}
