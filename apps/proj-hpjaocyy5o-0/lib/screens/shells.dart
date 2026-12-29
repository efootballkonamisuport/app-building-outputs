import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../state.dart';
import '../widgets/common.dart';
import '../widgets/sheet_utils.dart';
import '../widgets/sheets.dart';
import 'account_tab.dart';
import 'orders_tabs.dart';
import 'store_tab.dart';

class ShopperShell extends StatefulWidget {
  const ShopperShell({super.key});

  @override
  State<ShopperShell> createState() => _ShopperShellState();
}

class _ShopperShellState extends State<ShopperShell> {
  int _index = 0;

  Future<void> _openCart() async {
    final goToCheckout = await showDetentSheet<bool>(
      context,
      initialSize: 0.8,
      minSize: 0.5,
      maxSize: 0.94,
      builder: (sheetContext, scrollController) =>
          CartSheet(scrollController: scrollController),
    );
    if (!mounted || goToCheckout != true) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 160));
    if (!mounted) {
      return;
    }
    final order = await showDetentSheet<Order>(
      context,
      initialSize: 0.9,
      minSize: 0.55,
      maxSize: 0.97,
      builder: (sheetContext, scrollController) =>
          CheckoutSheet(scrollController: scrollController),
    );
    if (!mounted || order == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _index = 1;
    });
    showAppSnack(
      context,
      'تم إرسال الطلب ${order.id} إلى المسؤول للمراجعة.',
      icon: Icons.schedule_send_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          StoreTab(onOpenCart: _openCart),
          MyOrdersTab(
            onStartShopping: () {
              setState(() {
                _index = 0;
              });
            },
          ),
          const AccountTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) {
          HapticFeedback.selectionClick();
          setState(() {
            _index = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded),
            label: 'المتجر',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'طلباتي',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  Widget _pendingIcon(IconData icon, int count) {
    return Badge(
      isLabelVisible: count > 0,
      label: Text(count > 99 ? '99+' : '$count'),
      child: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final pendingCount = state.pendingOrders.length;

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          PendingOrdersTab(
            onShowAll: () {
              setState(() {
                _index = 1;
              });
            },
          ),
          const AllOrdersTab(),
          const AccountTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) {
          HapticFeedback.selectionClick();
          setState(() {
            _index = index;
          });
        },
        destinations: [
          NavigationDestination(
            icon: _pendingIcon(Icons.pending_actions_outlined, pendingCount),
            selectedIcon: _pendingIcon(
              Icons.pending_actions_rounded,
              pendingCount,
            ),
            label: 'للمراجعة',
          ),
          const NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt_rounded),
            label: 'كل الطلبات',
          ),
          const NavigationDestination(
            icon: Icon(Icons.admin_panel_settings_outlined),
            selectedIcon: Icon(Icons.admin_panel_settings_rounded),
            label: 'الحساب',
          ),
        ],
      ),
    );
  }
}
