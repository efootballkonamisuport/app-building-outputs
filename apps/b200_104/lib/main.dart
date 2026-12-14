import 'package:flutter/material.dart';

import 'screens/recipe_list_screen.dart';
import 'state/recipe_box.dart';
import 'state/recipe_scope.dart';

void main() {
  runApp(const RecipeBoxApp());
}

class RecipeBoxApp extends StatefulWidget {
  const RecipeBoxApp({super.key});

  @override
  State<RecipeBoxApp> createState() => _RecipeBoxAppState();
}

class _RecipeBoxAppState extends State<RecipeBoxApp> {
  final RecipeBox _box = RecipeBox();

  @override
  void dispose() {
    _box.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFFE8590C);
    return RecipeScope(
      box: _box,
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
        home: const RecipeListScreen(),
      ),
    );
  }
}
