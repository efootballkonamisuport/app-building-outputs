import 'package:flutter/material.dart';

import 'habits.dart';
import 'home.dart';

void main() => runApp(const BoundApp());

class BoundApp extends StatefulWidget {
  const BoundApp({super.key});

  @override
  State<BoundApp> createState() => _BoundAppState();
}

class _BoundAppState extends State<BoundApp> {
  final HabitTracker _tracker = HabitTracker();

  @override
  void dispose() {
    _tracker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF00696D);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bound',
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
      ),
      home: HabitHomeScreen(tracker: _tracker),
    );
  }
}
