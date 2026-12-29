import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'models.dart';
import 'screens/login_screen.dart';
import 'screens/shells.dart';
import 'state.dart';
import 'theme.dart';

void main() {
  runApp(const StoreApp());
}

class StoreApp extends StatefulWidget {
  final AppState? state;

  const StoreApp({super.key, this.state});

  @override
  State<StoreApp> createState() => _StoreAppState();
}

class _StoreAppState extends State<StoreApp> {
  late final AppState _state = widget.state ?? AppState();
  late final bool _ownsState = widget.state == null;

  @override
  void dispose() {
    if (_ownsState) {
      _state.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'متجر إلكتروني',
        debugShowCheckedModeBanner: false,
        theme: StoreTheme.light(),
        darkTheme: StoreTheme.dark(),
        themeMode: ThemeMode.system,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const _RootGate(),
      ),
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final role = state.role;
    if (role == null) {
      return const LoginScreen();
    }
    return role == UserRole.admin ? const AdminShell() : const ShopperShell();
  }
}
