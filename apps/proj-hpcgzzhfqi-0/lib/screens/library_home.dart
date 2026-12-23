import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/book.dart';
import '../state/library_controller.dart';
import 'downloads_page.dart';
import 'library_page.dart';
import 'reader_page.dart';
import 'search_page.dart';

class LibraryHome extends StatefulWidget {
  const LibraryHome({super.key, required this.controller});

  final LibraryController controller;

  @override
  State<LibraryHome> createState() => _LibraryHomeState();
}

class _LibraryHomeState extends State<LibraryHome> {
  final FocusNode _searchFocus = FocusNode();
  late final List<Widget> _pages;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _pages = [
      LibraryPage(
        controller: widget.controller,
        onOpenSearch: _openSearch,
        onOpenBook: _openBook,
      ),
      SearchPage(
        controller: widget.controller,
        focusNode: _searchFocus,
        onOpenBook: _openBook,
      ),
      DownloadsPage(
        controller: widget.controller,
        onBrowseLibrary: () => _selectTab(0),
        onOpenBook: _openBook,
      ),
    ];
  }

  void _selectTab(int index) {
    if (index == _index) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _index = index);
  }

  void _openSearch() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _index = 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _searchFocus.requestFocus();
      }
    });
  }

  Future<void> _openBook(Book book) async {
    HapticFeedback.selectionClick();
    widget.controller.openBook(book.id);
    if (!mounted) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ReaderPage(
          controller: widget.controller,
          book: book,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _selectTab(0);
        }
      },
      child: Scaffold(
        backgroundColor: scheme.surface,
        body: IndexedStack(index: _index, children: _pages),
        bottomNavigationBar: keyboardVisible
            ? null
            : NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: (index) {
                  if (index != _index) {
                    HapticFeedback.selectionClick();
                  }
                  _selectTab(index);
                },
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.local_library_outlined),
                    selectedIcon: Icon(Icons.local_library_rounded),
                    label: 'المكتبة',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.search_outlined),
                    selectedIcon: Icon(Icons.search_rounded),
                    label: 'البحث',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.download_for_offline_outlined),
                    selectedIcon: Icon(Icons.download_for_offline_rounded),
                    label: 'التنزيلات',
                  ),
                ],
              ),
      ),
    );
  }
}
