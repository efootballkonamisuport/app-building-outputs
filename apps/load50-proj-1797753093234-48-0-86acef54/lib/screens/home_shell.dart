import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker_controller.dart';
import '../widgets/habit_editor_sheet.dart';
import 'habits_screen.dart';
import 'progress_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final HabitTrackerController _controller = HabitTrackerController();
  int _selectedIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openEditor({Habit? habit}) async {
    final result = await showHabitEditor(
      context,
      controller: _controller,
      habit: habit,
    );
    if (!mounted || result == null) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();

    switch (result.outcome) {
      case HabitEditorOutcome.saved:
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              result.isNew
                  ? '${result.habit.title} added to your checklist.'
                  : '${result.habit.title} updated.',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
        break;
      case HabitEditorOutcome.deleted:
        final deletedIndex = result.deletedIndex ?? 0;
        messenger.showSnackBar(
          SnackBar(
            content: Text('${result.habit.title} deleted.'),
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                _controller.restoreHabit(result.habit, deletedIndex);
              },
            ),
          ),
        );
        break;
    }
  }

  void _selectDestination(int index) {
    if (index == _selectedIndex) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          TodayScreen(
            controller: _controller,
            onAddHabit: () => _openEditor(),
          ),
          ProgressScreen(
            controller: _controller,
            onAddHabit: () => _openEditor(),
          ),
          HabitsScreen(
            controller: _controller,
            onAddHabit: () => _openEditor(),
            onEditHabit: (habit) => _openEditor(habit: habit),
          ),
        ],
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
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt_rounded),
            label: 'Habits',
          ),
        ],
      ),
    );
  }
}
