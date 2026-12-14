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
  final WorkoutStore _store = WorkoutStore()..seedDemo();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bound b200_015',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFE3592B),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFE3592B),
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: HomeScreen(store: _store),
    );
  }
}
