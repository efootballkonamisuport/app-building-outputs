import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models.dart';
import 'store.dart';
import 'widgets.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({
    super.key,
    required this.store,
    required this.onBrowseGames,
    required this.onOpenOrder,
  });

  final AppStore store;
  final VoidCallback onBrowseGames;
  final ValueChanged<String> onOpenOrder;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  OrderStatus? _filter;

  void _setFilter(OrderStatus? status) {
    HapticFeedback.selectionClick();
    setState(() => _filter = status);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('طلباتي')),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final allOrders = widget.store.orders;
          if (allOrders.isEmpty) {
            return EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'لا توجد طلبات بعد',
              message: 'ابدأ بشحن حسابك في فري فاير أو ببجي وستظهر طلباتك هنا.',
              action: FilledButton.icon(
                onPressed: widget.onBrowseGames,
                icon: const Icon(Icons.sports_esports_rounded),
                label: const Text('تصفح الألعاب'),
              ),
            );
          }

          final orders = _filter == null
              ? allOrders
              : allOrders.where((order) => order.status == _filter).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('الكل'),
                        selected: _filter == null,
                        onSelected: (_) => _setFilter(null),
                      ),
                      for (final status in OrderStatus.values)
                        ChoiceChip(
                          label: Text(status.label),
                          selected: _filter == status,
                          onSelected: (_) => _setFilter(status),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: orders.isEmpty
                    ? EmptyState(
                        icon: Icons.filter_alt_off_outlined,
                        title: 'لا توجد طلبات بهذه الحالة',
                        message: 'جرّب حالة أخرى أو اعرض جميع الطلبات.',
                        action: OutlinedButton.icon(
                          onPressed: () => _setFilter(null),
                          icon: const Icon(Icons.list_alt_rounded),
                          label: const Text('عرض كل الطلبات'),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                        itemCount: orders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          return _OrderCard(
                            order: order,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              widget.onOpenOrder(order.id);
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EmojiAvatar(emoji: order.gameEmoji, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.gameName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      order.packageLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusBadge(status: order.status),
              Text(
                formatSdg(order.amount),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(),
          const SizedBox(height: 10),
          Text(
            'رقم الطلب ${order.id}',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formatDateTime(order.createdAt),
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({
    super.key,
    required this.store,
    required this.orderId,
    required this.onReorder,
  });

  final AppStore store;
  final String orderId;
  final ValueChanged<String> onReorder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final order = store.orderById(orderId);
        if (order == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('تفاصيل الطلب')),
            body: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'الطلب غير موجود',
              message: 'قد تكون البيانات التجريبية أُعيد تعيينها.',
              action: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('العودة للطلبات'),
              ),
            ),
          );
        }

        final visual = statusVisual(context, order.status);
        final game = store.gameById(order.gameId);
        final canReorder = game != null && game.isActive;

        return Scaffold(
          appBar: AppBar(title: const Text('تفاصيل الطلب')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              AppCard(
                color: visual.background,
                borderColor: Colors.transparent,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        visual.icon,
                        size: 28,
                        color: visual.foreground,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.status.label,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: visual.foreground,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            order.status.description,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: visual.foreground,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        EmojiAvatar(emoji: order.gameEmoji, size: 52),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.gameName,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                order.packageLabel,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 8),
                    DetailRow(label: 'رقم الطلب', value: order.id),
                    DetailRow(label: 'معرّف اللاعب', value: order.playerId),
                    DetailRow(
                      label: 'طريقة الدفع',
                      value:
                          '${order.paymentMethod.label} • ${maskAccount(order.paymentAccount)}',
                    ),
                    DetailRow(
                      label: 'تاريخ الطلب',
                      value: formatDateTime(order.createdAt),
                    ),
                    DetailRow(
                      label: 'الإجمالي',
                      valueWidget: Text(
                        formatSdg(order.amount),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const SectionHeader(title: 'سجل الطلب'),
              const SizedBox(height: 8),
              AppCard(child: _OrderTimeline(events: order.events)),
            ],
          ),
          bottomNavigationBar: BottomActionBar(
            child: FilledButton.icon(
              onPressed: canReorder
                  ? () {
                      HapticFeedback.selectionClick();
                      onReorder(game.id);
                    }
                  : null,
              icon: const Icon(Icons.replay_rounded),
              label: Text(
                canReorder ? 'إعادة الطلب' : 'اللعبة غير متاحة حالياً',
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OrderTimeline extends StatelessWidget {
  const _OrderTimeline({required this.events});

  final List<OrderEvent> events;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      children: [
        for (var i = 0; i < events.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 20,
                  child: Column(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: statusVisual(context, events[i].status)
                              .foreground,
                        ),
                      ),
                      if (i < events.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.symmetric(vertical: 2),
                            color: scheme.outlineVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i == events.length - 1 ? 0 : 18,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              events[i].status.label,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              formatDateTime(events[i].at),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          events[i].note,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
