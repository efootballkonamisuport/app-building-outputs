import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'state/workout_store.dart';

void main() {
  runApp(const WorkoutLogApp());
}

class WorkoutLogApp extends StatefulWidget {
  const WorkoutLogApp({super.key});

  @override
  State<WorkoutLogApp> createState() => _WorkoutLogAppState();
}

class _WorkoutLogAppState extends State<WorkoutLogApp> {
  final WorkoutStore _store = WorkoutStore();

  static const Color _seed = Color(0xFF6750A4);

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Workout Log',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: _seed,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: _seed,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: HomeScreen(store: _store),
    );
  }
}
