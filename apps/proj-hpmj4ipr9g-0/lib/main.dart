import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/home_screen.dart';
import 'state/note_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const StudyNotesApp());
}

class StudyNotesApp extends StatefulWidget {
  const StudyNotesApp({super.key});

  @override
  State<StudyNotesApp> createState() => _StudyNotesAppState();
}

class _StudyNotesAppState extends State<StudyNotesApp> {
  final NoteStore _store = NoteStore();
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  void _toggleTheme() {
    final brightness = switch (_themeMode) {
      ThemeMode.dark => Brightness.dark,
      ThemeMode.light => Brightness.light,
      ThemeMode.system =>
        WidgetsBinding.instance.platformDispatcher.platformBrightness,
    };
    setState(() {
      _themeMode =
          brightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مفكرة مراجعات',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: HomeScreen(
        store: _store,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
