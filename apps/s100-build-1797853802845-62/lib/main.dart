import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_scope.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const Stress62App());
}

class Stress62App extends StatefulWidget {
  const Stress62App({super.key});

  @override
  State<Stress62App> createState() => _Stress62AppState();
}

class _Stress62AppState extends State<Stress62App> {
  late final HabitStore _store = HabitStore.seeded();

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
        title: 'Stress 62',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(Brightness.light),
        darkTheme: buildAppTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: const HomeShell(),
      ),
    );
  }
}
