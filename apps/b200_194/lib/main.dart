import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'state/recipe_store.dart';

void main() {
  runApp(const RecipeBoxApp());
}

class RecipeBoxApp extends StatefulWidget {
  const RecipeBoxApp({super.key});

  @override
  State<RecipeBoxApp> createState() => _RecipeBoxAppState();
}

class _RecipeBoxAppState extends State<RecipeBoxApp> {
  final RecipeStore _store = RecipeStore();

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFFB3541E);
    return RecipeScope(
      store: _store,
      child: MaterialApp(
        title: 'Recipe Box',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: seed),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: seed,
            brightness: Brightness.dark,
          ),
        ),
        themeMode: ThemeMode.system,
        home: const HomeScreen(),
      ),
    );
  }
}

class RecipeScope extends InheritedNotifier<RecipeStore> {
  const RecipeScope({
    super.key,
    required RecipeStore store,
    required super.child,
  }) : super(notifier: store);

  static RecipeStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<RecipeScope>();
    assert(scope != null, 'No RecipeScope found in the widget tree.');
    return scope!.notifier!;
  }
}
