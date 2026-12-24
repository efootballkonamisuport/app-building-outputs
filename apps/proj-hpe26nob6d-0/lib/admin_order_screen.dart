import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models.dart';
import 'store.dart';
import 'widgets.dart';

class AdminOrderScreen extends StatefulWidget {
  const AdminOrderScreen({
    super.key,
    required this.store,
    required this.orderId,
  });

  final AppStore store;
  final String orderId;

  @override
  State<AdminOrderScreen> createState() => _AdminOrderScreenState();
}

class _AdminOrderScreenState extends State<AdminOrderScreen> {
  final TextEditingController _noteController = TextEditingController();
  OrderStatus? _status;

  @override
  void initState() {
    super.initState();
    _status = widget.store.orderById(widget.orderId)?.status;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _save(Order order) {
    final selected = _status;
    if (selected == null) return;
    final note = _noteController.text.trim();
    if (selected == order.status && note.isEmpty) {
      HapticFeedback.selectionClick();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('اختر حالة جديدة أو أضف ملاحظة أولاً.'),
          ),
        );
      return;
    }
    HapticFeedback.mediumImpact();
    final changed = widget.store.updateOrderStatus(
      widget.orderId,
      selected,
      note: note.isEmpty ? null : note,
    );
    final messenger = ScaffoldMessenger.of(context);
    if (changed) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('تم تحديث حالة الطلب ${widget.orderId}.')),
        );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final order = widget.store.orderById(widget.orderId);
        if (order == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('تحديث الطلب')),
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

        final selected = _status ?? order.status;
        final visual = statusVisual(context, selected);
        return Scaffold(
          appBar: AppBar(title: const Text('تحديث الطلب')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              AppCard(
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
                              const SizedBox(height: 4),
                              Text(
                                'معرّف اللاعب: ${order.playerId}',
                                style: theme.textTheme.bodySmall?.copyWith(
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
                    DetailRow(
                      label: 'طريقة الدفع',
                      value:
                          '${order.paymentMethod.label} • ${maskAccount(order.paymentAccount)}',
                    ),
                    DetailRow(label: 'المبلغ', value: formatSdg(order.amount)),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const SectionHeader(title: 'حالة الطلب'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in OrderStatus.values)
                    ChoiceChip(
                      showCheckmark: false,
                      avatar: Icon(
                        statusVisual(context, status).icon,
                        size: 18,
                        color: selected == status
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                      ),
                      label: Text(status.label),
                      selected: selected == status,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() => _status = status);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: visual.background,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(visual.icon, size: 22, color: visual.foreground),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${selected.label}: ${selected.description}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: visual.foreground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'ملاحظة للعميل (اختياري)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _noteController,
                maxLines: 3,
                maxLength: 140,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  hintText: 'مثال: تم شحن الحساب، استمتع باللعب!',
                  helperText: 'ستظهر الملاحظة في سجل تتبع الطلب.',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'آخر تحديث: ${formatDateTime(order.updatedAt)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          bottomNavigationBar: BottomActionBar(
            child: FilledButton.icon(
              onPressed: () => _save(order),
              icon: const Icon(Icons.save_rounded),
              label: const Text('حفظ التحديث'),
            ),
          ),
        );
      },
    );
  }
}
