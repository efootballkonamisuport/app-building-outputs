import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'habit_tracker_state.dart';
import 'pages/habits_page.dart';
import 'pages/progress_page.dart';
import 'pages/today_page.dart';
import 'theme.dart';

void main() {
  runApp(const StressApp());
}

class StressApp extends StatefulWidget {
  const StressApp({super.key, this.state});

  final HabitTrackerState? state;

  @override
  State<StressApp> createState() => _StressAppState();
}

class _StressAppState extends State<StressApp> {
  late HabitTrackerState _state;
  late bool _ownsState;

  @override
  void initState() {
    super.initState();
    _state = widget.state ?? HabitTrackerState();
    _ownsState = widget.state == null;
  }

  @override
  void didUpdateWidget(covariant StressApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state != oldWidget.state) {
      if (_ownsState) _state.dispose();
      _state = widget.state ?? HabitTrackerState();
      _ownsState = widget.state == null;
    }
  }

  @override
  void dispose() {
    if (_ownsState) _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 57',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(state: _state),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.state});

  final HabitTrackerState state;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: [
              TodayPage(state: widget.state),
              HabitsPage(state: widget.state),
              ProgressPage(state: widget.state),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (index) {
              if (index == _index) return;
              HapticFeedback.selectionClick();
              setState(() => _index = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.today_outlined),
                selectedIcon: Icon(Icons.today_rounded),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.fact_check_outlined),
                selectedIcon: Icon(Icons.fact_check_rounded),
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
      },
    );
  }
}
