import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const Stress92App());
}

class Stress92App extends StatefulWidget {
  const Stress92App({super.key, this.store});

  final HabitStore? store;

  @override
  State<Stress92App> createState() => _Stress92AppState();
}

class _Stress92AppState extends State<Stress92App> {
  late final HabitStore _store = widget.store ?? HabitStore.seeded();
  late final bool _ownsStore = widget.store == null;

  @override
  void dispose() {
    if (_ownsStore) _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HabitScope(
      notifier: _store,
      child: MaterialApp(
        title: 'Stress 92',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        home: const HomeShell(),
      ),
    );
  }
}
