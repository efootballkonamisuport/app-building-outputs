import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(HabitTrackerApp(store: HabitStore.seeded()));
}

class HabitTrackerApp extends StatelessWidget {
  const HabitTrackerApp({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load 38-0',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(store: store),
    );
  }
}
