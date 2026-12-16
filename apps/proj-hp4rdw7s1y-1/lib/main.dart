import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'fireworks_screen.dart';

void main() {
  runApp(const FireworksApp());
}

class FireworksApp extends StatelessWidget {
  const FireworksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fireworks Fun',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const FireworksScreen(),
    );
  }
}
