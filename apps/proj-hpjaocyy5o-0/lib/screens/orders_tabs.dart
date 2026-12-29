import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../state.dart';
import '../widgets/common.dart';
import '../widgets/order_card.dart';
import '../widgets/sheets.dart';

Future<void> approveOrderAction(
  BuildContext context,
  AppState state,
  Order order,
) async {
  HapticFeedback.mediumImpact();
  state.updateOrderStatus(order.id, OrderStatus.approved);
  showAppSnack(
    context,
    'تمت الموافقة على الطلب ${order.id}.',
    icon: Icons.verified_rounded,
  );
}

Future<void> rejectOrderAction(
  BuildContext context,
  AppState state,
  Order order,
) async {
  final reason = await showRejectOrderSheet(context, order);
  if (reason == null || !context.mounted) {
    return;
  }
  HapticFeedback.mediumImpact();
  state.updateOrderStatus(order.id, OrderStatus.rejected, note: reason);
  showAppSnack(
    context,
    'تم رفض الطلب ${order.id}.',
    icon: Icons.cancel_rounded,
  );
}

class MyOrdersTab extends StatelessWidget {
  final VoidCallback onStartShopping;

  const MyOrdersTab({super.key, required this.onStartShopping});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final email = state.email;
    final orders = email == null
        ? const <Order>[]
        : state.ordersFor(email);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            pinned: true,
            automaticallyImplyLeading: false,
            title: const Text('طلباتي'),
            backgroundColor: scheme.surface,
          ),
          if (orders.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Center(
                  child: EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'لا توجد طلبات بعد',
                    message:
                        'أضف منتجات إلى السلة، واختر طريقة الدفع، وأرفق صورة إشعار التحويل ثم أرسل طلبك للمسؤول للموافقة عليه.',
                    action: FilledButton.icon(
                      onPressed: onStartShopping,
                      icon: const Icon(Icons.storefront_rounded),
                      label: const Text('ابدأ التسوق'),
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.track_changes_rounded,
                          size: 20,
                          color: scheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'تظهر هنا حالة كل طلب: بانتظار الموافقة، تمت الموافقة، أو مرفوض مع السبب.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSecondaryContainer,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final order in orders)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: OrderCard(order: order),
                    ),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

class PendingOrdersTab extends StatelessWidget {
  final VoidCallback onShowAll;

  const PendingOrdersTab({super.key, required this.onShowAll});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final pending = state.pendingOrders;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            pinned: true,
            automaticallyImplyLeading: false,
            title: const Text('طلبات بانتظار الموافقة'),
            backgroundColor: scheme.surface,
          ),
          if (pending.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Center(
                  child: EmptyState(
                    icon: Icons.task_alt_rounded,
                    title: 'لا توجد طلبات معلقة',
                    message:
                        'تمت مراجعة كل الطلبات الواردة. يمكنك الاطلاع على السجل الكامل وحالات الطلبات السابقة.',
                    action: FilledButton.icon(
                      onPressed: onShowAll,
                      icon: const Icon(Icons.list_alt_rounded),
                      label: const Text('عرض كل الطلبات'),
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.fact_check_outlined,
                          size: 20,
                          color: scheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'راجع المنتجات والمبلغ وصورة إشعار التحويل، ثم وافق على الطلب أو ارفضه مع كتابة السبب.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSecondaryContainer,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final order in pending)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: OrderCard(
                        order: order,
                        adminView: true,
                        showCustomer: true,
                        onApprove: () =>
                            approveOrderAction(context, state, order),
                        onReject: () =>
                            rejectOrderAction(context, state, order),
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

class AllOrdersTab extends StatefulWidget {
  const AllOrdersTab({super.key});

  @override
  State<AllOrdersTab> createState() => _AllOrdersTabState();
}

class _AllOrdersTabState extends State<AllOrdersTab> {
  OrderStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final all = state.allOrders;
    final filtered = _filter == null
        ? all
        : all.where((order) => order.status == _filter).toList(growable: false);
    final options = <(OrderStatus?, String)>[
      (null, 'الكل'),
      (OrderStatus.pending, 'بانتظار الموافقة'),
      (OrderStatus.approved, 'موافَق عليها'),
      (OrderStatus.rejected, 'مرفوضة'),
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            pinned: true,
            automaticallyImplyLeading: false,
            title: const Text('كل الطلبات'),
            backgroundColor: scheme.surface,
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final option in options)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ChoiceChip(
                            label: Text(option.$2),
                            selected: _filter == option.$1,
                            onSelected: (_) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _filter = option.$1;
                              });
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (filtered.isEmpty)
                  EmptyState(
                    icon: Icons.filter_alt_off_outlined,
                    title: all.isEmpty
                        ? 'لا توجد طلبات بعد'
                        : 'لا توجد طلبات في هذا التصنيف',
                    message: all.isEmpty
                        ? 'ستظهر طلبات المتسوقين هنا بمجرد إرسالها من المتجر.'
                        : 'جرّب تصنيفاً آخر لمراجعة بقية الطلبات.',
                    action: all.isEmpty
                        ? null
                        : OutlinedButton.icon(
                            onPressed: () {
                              setState(() {
                                _filter = null;
                              });
                            },
                            icon: const Icon(Icons.list_alt_rounded),
                            label: const Text('عرض كل الطلبات'),
                          ),
                  )
                else
                  for (final order in filtered)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: OrderCard(
                        order: order,
                        adminView: true,
                        showCustomer: true,
                        onApprove: () =>
                            approveOrderAction(context, state, order),
                        onReject: () =>
                            rejectOrderAction(context, state, order),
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
