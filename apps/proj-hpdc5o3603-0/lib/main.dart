import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/listen_screen.dart';
import 'screens/shelves_screen.dart';
import 'state.dart';
import 'theme.dart';

void main() {
  runApp(const MyLibraryApp());
}

class MyLibraryApp extends StatefulWidget {
  const MyLibraryApp({super.key});

  @override
  State<MyLibraryApp> createState() => _MyLibraryAppState();
}

class _MyLibraryAppState extends State<MyLibraryApp> {
  late final LibraryState _state;

  @override
  void initState() {
    super.initState();
    _state = LibraryState();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LibraryScope(
      state: _state,
      child: MaterialApp(
        title: 'مكتبة الأدب العربي',
        debugShowCheckedModeBanner: false,
        theme: buildLightTheme(),
        darkTheme: buildDarkTheme(),
        themeMode: ThemeMode.system,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: const RootShell(),
      ),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;
  int _libraryKey = 0;
  String? _libraryCategory;

  void _openCategory(String category) {
    setState(() {
      _libraryCategory = category;
      _libraryKey += 1;
      _index = 1;
    });
  }

  void _browseLibrary() {
    setState(() {
      _libraryCategory = null;
      _libraryKey += 1;
      _index = 1;
    });
  }

  void _openListen() {
    setState(() => _index = 2);
  }

  void _selectTab(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      if (index == 1 && _index != 1) {
        _libraryCategory = null;
        _libraryKey += 1;
      }
      _index = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            onOpenCategory: _openCategory,
            onOpenListen: _openListen,
          ),
          LibraryScreen(
            key: ValueKey<String>('library-$_libraryKey'),
            initialCategory: _libraryCategory,
          ),
          const ListenScreen(),
          ShelvesScreen(onBrowseLibrary: _browseLibrary),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.4)),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _selectTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'المكتبة',
            ),
            NavigationDestination(
              icon: Icon(Icons.headphones_outlined),
              selectedIcon: Icon(Icons.headphones_rounded),
              label: 'الاستماع',
            ),
            NavigationDestination(
              icon: Icon(Icons.collections_bookmark_outlined),
              selectedIcon: Icon(Icons.collections_bookmark_rounded),
              label: 'رفوفي',
            ),
          ],
        ),
      ),
    );
  }
}
