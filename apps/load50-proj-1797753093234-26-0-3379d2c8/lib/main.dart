import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_tracker.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const Load260App());
}

class Load260App extends StatefulWidget {
  const Load260App({super.key, this.tracker});

  final HabitTracker? tracker;

  @override
  State<Load260App> createState() => _Load260AppState();
}

class _Load260AppState extends State<Load260App> {
  late final HabitTracker _tracker;
  late final bool _ownsTracker;

  @override
  void initState() {
    super.initState();
    _ownsTracker = widget.tracker == null;
    _tracker = widget.tracker ?? HabitTracker();
  }

  @override
  void dispose() {
    if (_ownsTracker) {
      _tracker.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load 26-0',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(tracker: _tracker),
    );
  }
}
