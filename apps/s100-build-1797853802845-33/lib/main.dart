import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const Stress33App());
}

class Stress33App extends StatefulWidget {
  const Stress33App({super.key});

  @override
  State<Stress33App> createState() => _Stress33AppState();
}

class _Stress33AppState extends State<Stress33App> {
  late final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 33',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      builder: (BuildContext context, Widget? child) {
        final TextScaler systemScaler = MediaQuery.textScalerOf(context);
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: systemScaler.clamp(maxScaleFactor: 1.6),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: HomeShell(store: _store),
    );
  }
}
