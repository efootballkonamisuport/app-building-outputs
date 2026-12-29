import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import 'receipt_preview.dart';
import 'sheets.dart';

class OrderCard extends StatelessWidget {
  final Order order;
  final bool adminView;
  final bool showCustomer;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const OrderCard({
    super.key,
    required this.order,
    this.adminView = false,
    this.showCustomer = false,
    this.onApprove,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isFawry = order.method == PaymentMethod.fawry;
    final methodBg = isFawry
        ? scheme.primaryContainer
        : scheme.tertiaryContainer;
    final methodFg = isFawry
        ? scheme.onPrimaryContainer
        : scheme.onTertiaryContainer;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'طلب ${order.id}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                formatDateTime(order.createdAt),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              _StatusChip(status: order.status),
            ],
          ),
          if (showCustomer) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.person_outline_rounded,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    order.customerEmail,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          for (final line in order.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      '${line.emoji} ${line.name}',
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.35),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '×${line.quantity}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatPrice(line.total),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          const Divider(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  'الإجمالي',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatPrice(order.total),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MetaBadge(
                icon: order.method.icon,
                label: order.method.label,
                background: methodBg,
                foreground: methodFg,
              ),
              _MetaBadge(
                icon: Icons.shopping_bag_outlined,
                label: '${order.itemCount} منتج',
                background: scheme.surfaceContainerHighest,
                foreground: scheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ReceiptPreview(
            method: order.method,
            variant: order.receiptVariant,
            reference: order.receiptReference,
            amount: order.total,
            dense: true,
          ),
          const SizedBox(height: 4),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => showReceiptDetailsSheet(context, order),
              icon: const Icon(Icons.zoom_in_rounded, size: 18),
              label: const Text('عرض صورة الإشعار'),
            ),
          ),
          const SizedBox(height: 4),
          _OrderProgress(status: order.status),
          if (order.status == OrderStatus.pending)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'طلبك قيد المراجعة من قبل المسؤول. سنحدّث الحالة هنا بعد التحقق من الإشعار.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
            ),
          if (order.status == OrderStatus.approved)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.verified_rounded,
                    size: 18,
                    color: successForeground(context),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'تمت الموافقة على الطلب، وسيتم تجهيزه للتوصيل.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (order.status == OrderStatus.rejected)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 20,
                    color: scheme.onErrorContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تم رفض الطلب',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onErrorContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (order.adminNote != null &&
                            order.adminNote!.trim().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            'السبب: ${order.adminNote}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onErrorContainer,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (adminView && order.status == OrderStatus.pending) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: scheme.error,
                      side: BorderSide(
                        color: scheme.error.withValues(alpha: 0.6),
                      ),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 20),
                    label: const Text('رفض'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onApprove,
                    icon: const Icon(Icons.check_rounded, size: 20),
                    label: const Text('موافقة'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final OrderStatus status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Color background;
    final Color foreground;
    final IconData icon;
    switch (status) {
      case OrderStatus.pending:
        background = warningContainerColor(context);
        foreground = warningForeground(context);
        icon = Icons.hourglass_top_rounded;
      case OrderStatus.approved:
        background = successContainerColor(context);
        foreground = successForeground(context);
        icon = Icons.verified_rounded;
      case OrderStatus.rejected:
        background = scheme.errorContainer;
        foreground = scheme.onErrorContainer;
        icon = Icons.cancel_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              status.label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  const _MetaBadge({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderProgress extends StatelessWidget {
  final OrderStatus status;

  const _OrderProgress({required this.status});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final Color reviewBg;
    final Color reviewFg;
    final IconData reviewIcon;
    if (status == OrderStatus.pending) {
      reviewBg = warningContainerColor(context);
      reviewFg = warningForeground(context);
      reviewIcon = Icons.hourglass_top_rounded;
    } else {
      reviewBg = scheme.secondaryContainer;
      reviewFg = scheme.onSecondaryContainer;
      reviewIcon = Icons.fact_check_rounded;
    }

    final Color decisionBg;
    final Color decisionFg;
    final IconData decisionIcon;
    switch (status) {
      case OrderStatus.pending:
        decisionBg = scheme.surfaceContainerHighest;
        decisionFg = scheme.onSurfaceVariant;
        decisionIcon = Icons.radio_button_unchecked_rounded;
      case OrderStatus.approved:
        decisionBg = successContainerColor(context);
        decisionFg = successForeground(context);
        decisionIcon = Icons.check_circle_rounded;
      case OrderStatus.rejected:
        decisionBg = scheme.errorContainer;
        decisionFg = scheme.onErrorContainer;
        decisionIcon = Icons.cancel_rounded;
    }

    final Color reviewLine;
    if (status == OrderStatus.pending) {
      reviewLine = scheme.outlineVariant;
    } else if (status == OrderStatus.approved) {
      reviewLine = successForeground(context).withValues(alpha: 0.6);
    } else {
      reviewLine = scheme.error.withValues(alpha: 0.6);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _ProgressStep(
            icon: Icons.send_rounded,
            label: 'أُرسل',
            background: scheme.primaryContainer,
            foreground: scheme.onPrimaryContainer,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 15),
            child: Container(height: 3, color: scheme.primary.withValues(alpha: 0.45)),
          ),
        ),
        Expanded(
          child: _ProgressStep(
            icon: reviewIcon,
            label: 'مراجعة',
            background: reviewBg,
            foreground: reviewFg,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 15),
            child: Container(height: 3, color: reviewLine),
          ),
        ),
        Expanded(
          child: _ProgressStep(
            icon: decisionIcon,
            label: 'القرار',
            background: decisionBg,
            foreground: decisionFg,
          ),
        ),
      ],
    );
  }
}

class _ProgressStep extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  const _ProgressStep({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(color: background, shape: BoxShape.circle),
          child: Icon(icon, size: 18, color: foreground),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
