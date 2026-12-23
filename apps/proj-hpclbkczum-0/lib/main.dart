import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'screens/guidance_screen.dart';
import 'screens/home_screen.dart';
import 'screens/journal_screen.dart';
import 'screens/serenity_screen.dart';
import 'theme.dart';
import 'widgets.dart';

void main() {
  runApp(const TaaamulApp());
}

class TaaamulApp extends StatefulWidget {
  const TaaamulApp({super.key});

  @override
  State<TaaamulApp> createState() => _TaaamulAppState();
}

class _TaaamulAppState extends State<TaaamulApp> {
  late final ReflectionState _state;

  @override
  void initState() {
    super.initState();
    _state = ReflectionState();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      notifier: _state,
      child: MaterialApp(
        title: 'تأمل',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const AppShell(),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _goTo(int index) {
    if (_index == index) {
      return;
    }
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() {
      _index = index;
    });
  }

  void _onDestinationSelected(int index) {
    if (_index == index) {
      return;
    }
    HapticFeedback.selectionClick();
    _goTo(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _index,
          children: [
            HomeScreen(
              onOpenJournal: () => _goTo(1),
              onOpenSerenity: () => _goTo(3),
            ),
            const JournalScreen(),
            GuidanceScreen(
              onOpenJournal: () => _goTo(1),
              onOpenSerenity: () => _goTo(3),
            ),
            SerenityScreen(onOpenGuidance: () => _goTo(2)),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        key: const Key('main-navigation'),
        selectedIndex: _index,
        onDestinationSelected: _onDestinationSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.spa_outlined),
            selectedIcon: Icon(Icons.spa_rounded),
            label: 'اليوم',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'يومياتي',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'الناس',
          ),
          NavigationDestination(
            icon: Icon(Icons.air_outlined),
            selectedIcon: Icon(Icons.air_rounded),
            label: 'سكينة',
          ),
        ],
      ),
    );
  }
}
