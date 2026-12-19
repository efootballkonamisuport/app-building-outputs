import 'package:flutter/material.dart';
import 'habit_scope.dart';
import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme.dart';

class HabitApp extends StatelessWidget {
  const HabitApp({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return HabitScope(
      store: store,
      child: MaterialApp(
        title: 'Load Test 23',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system,
        theme: buildAppTheme(Brightness.light),
        darkTheme: buildAppTheme(Brightness.dark),
        home: const HomeShell(),
      ),
    );
  }
}
