import 'package:flutter/material.dart';

import 'app_state.dart';
import 'screens/root_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const LensFlowApp());
}

class LensFlowApp extends StatefulWidget {
  const LensFlowApp({super.key});

  @override
  State<LensFlowApp> createState() => _LensFlowAppState();
}

class _LensFlowAppState extends State<LensFlowApp> {
  late final AppState _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        return MaterialApp(
          title: 'LensFlow',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _state.themeMode,
          builder: (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
          home: RootShell(state: _state),
        );
      },
    );
  }
}
