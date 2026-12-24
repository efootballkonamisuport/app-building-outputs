import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'admin_order_screen.dart';
import 'admin_screen.dart';
import 'checkout_flow.dart';
import 'orders_screen.dart';
import 'store.dart';
import 'storefront_screen.dart';
import 'theme.dart';

void main() {
  runApp(const GameTopUpApp());
}

class GameTopUpApp extends StatefulWidget {
  const GameTopUpApp({super.key});

  @override
  State<GameTopUpApp> createState() => _GameTopUpAppState();
}

class _GameTopUpAppState extends State<GameTopUpApp> {
  late final AppStore _store;

  @override
  void initState() {
    super.initState();
    _store = AppStore();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GameTopUp السودان',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: StoreShell(store: _store),
    );
  }
}

class StoreShell extends StatefulWidget {
  const StoreShell({super.key, required this.store});

  final AppStore store;

  @override
  State<StoreShell> createState() => _StoreShellState();
}

class _StoreShellState extends State<StoreShell> {
  int _index = 0;

  void _select(int index) {
    if (_index == index) return;
    setState(() => _index = index);
  }

  void _openGame(String gameId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameDetailScreen(
          store: widget.store,
          gameId: gameId,
          onGoToOrders: () => _select(2),
          onGoToStore: () => _select(0),
        ),
      ),
    );
  }

  void _openOrder(String orderId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OrderDetailScreen(
          store: widget.store,
          orderId: orderId,
          onReorder: _openGame,
        ),
      ),
    );
  }

  void _openAdminOrder(String orderId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdminOrderScreen(
          store: widget.store,
          orderId: orderId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            store: widget.store,
            onBrowseGames: () => _select(1),
            onOpenGame: _openGame,
            onOpenAdmin: () => _select(3),
          ),
          GamesScreen(
            store: widget.store,
            onOpenGame: _openGame,
            onOpenAdmin: () => _select(3),
          ),
          OrdersScreen(
            store: widget.store,
            onBrowseGames: () => _select(1),
            onOpenOrder: _openOrder,
          ),
          AdminScreen(
            store: widget.store,
            onOpenOrder: _openAdminOrder,
          ),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final activeOrders = widget.store.activeOrdersCount;
          return NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (index) {
              HapticFeedback.selectionClick();
              _select(index);
            },
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront_rounded),
                label: 'المتجر',
              ),
              const NavigationDestination(
                icon: Icon(Icons.sports_esports_outlined),
                selectedIcon: Icon(Icons.sports_esports_rounded),
                label: 'الألعاب',
              ),
              NavigationDestination(
                icon: Badge.count(
                  count: activeOrders,
                  isLabelVisible: activeOrders > 0,
                  child: const Icon(Icons.receipt_long_outlined),
                ),
                selectedIcon: Badge.count(
                  count: activeOrders,
                  isLabelVisible: activeOrders > 0,
                  child: const Icon(Icons.receipt_long_rounded),
                ),
                label: 'طلباتي',
              ),
              const NavigationDestination(
                icon: Icon(Icons.admin_panel_settings_outlined),
                selectedIcon: Icon(Icons.admin_panel_settings_rounded),
                label: 'الإدارة',
              ),
            ],
          );
        },
      ),
    );
  }
}
