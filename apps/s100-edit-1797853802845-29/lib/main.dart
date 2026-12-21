import 'package:flutter/material.dart';

import 'app_settings.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

void main() {
  runApp(const Stress29App());
}

class Stress29App extends StatefulWidget {
  const Stress29App({super.key});

  @override
  State<Stress29App> createState() => _Stress29AppState();
}

class _Stress29AppState extends State<Stress29App> {
  final AppSettings _settings = AppSettings();

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settings,
      builder: (context, _) {
        return MaterialApp(
          title: 'Stress 29',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(Brightness.light),
          darkTheme: buildAppTheme(Brightness.dark),
          themeMode: _settings.themeMode,
          home: HomeShell(settings: _settings),
        );
      },
    );
  }
}
