import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';

class StoreTab extends StatefulWidget {
  final VoidCallback onOpenCart;

  const StoreTab({super.key, required this.onOpenCart});

  @override
  State<StoreTab> createState() => _StoreTabState();
}

class _StoreTabState extends State<StoreTab> {
  String _selectedCategory = 'الكل';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final categories = <String>{
      'الكل',
      for (final product in state.products) product.category,
    }.toList(growable: false);
    final visible = _selectedCategory == 'الكل'
        ? state.products
        : state.products
              .where((product) => product.category == _selectedCategory)
              .toList(growable: false);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            pinned: true,
            automaticallyImplyLeading: false,
            title: const Text('متجر إلكتروني'),
            backgroundColor: scheme.surface,
            actions: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: CartButton(
                  count: state.cartCount,
                  onPressed: widget.onOpenCart,
                ),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const _StoreBanner(),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final category in categories)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: _selectedCategory == category,
                            onSelected: (_) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _selectedCategory = category;
                              });
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (visible.isEmpty)
                  const EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'لا توجد منتجات في هذا التصنيف',
                    message: 'جرّب تصنيفاً آخر أو عد إلى كل المنتجات.',
                  )
                else
                  for (final product in visible)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ProductCard(
                        product: product,
                        onAdd: () {
                          HapticFeedback.lightImpact();
                          state.addToCart(product.id);
                          showAppSnack(
                            context,
                            'تمت إضافة ${product.name} إلى السلة.',
                            icon: Icons.add_shopping_cart_rounded,
                            action: SnackBarAction(
                              label: 'عرض السلة',
                              onPressed: widget.onOpenCart,
                            ),
                          );
                        },
                      ),
                    ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreBanner extends StatelessWidget {
  const _StoreBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.storefront_rounded,
              color: scheme.onPrimary,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'منتجات محلية مختارة بعناية',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'تسوّق، ادفع عبر فوري أو ماي كاش، وأرفق إشعار التحويل ليصل طلبك إلى المسؤول للموافقة.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
