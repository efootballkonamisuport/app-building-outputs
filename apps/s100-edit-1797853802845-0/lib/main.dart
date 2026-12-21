import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const StressZeroApp());
}

class StressZeroApp extends StatefulWidget {
  const StressZeroApp({super.key});

  @override
  State<StressZeroApp> createState() => _StressZeroAppState();
}

class _StressZeroAppState extends State<StressZeroApp> {
  late final HabitStore _store;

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
    return HabitScope(
      store: _store,
      child: MaterialApp(
        title: 'Stress 0',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        home: const HomeShell(),
      ),
    );
  }
}
