import 'package:flutter/material.dart';

import 'state/habit_store.dart';
import 'theme/app_theme.dart';
import 'widgets/home_shell.dart';

void main() {
  runApp(const Stress49App());
}

class Stress49App extends StatefulWidget {
  const Stress49App({super.key});

  @override
  State<Stress49App> createState() => _Stress49AppState();
}

class _Stress49AppState extends State<Stress49App> {
  final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 49',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}
