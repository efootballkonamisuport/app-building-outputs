import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../state.dart';
import 'common.dart';
import 'receipt_preview.dart';
import 'sheet_utils.dart';

class CartSheet extends StatelessWidget {
  final ScrollController scrollController;

  const CartSheet({super.key, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final lines = state.cartLines;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final padding = EdgeInsets.fromLTRB(16, 0, 16, 24 + bottomInset);

    if (lines.isEmpty) {
      return ListView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: padding,
        children: [
          Text(
            'سلة التسوق',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          EmptyState(
            icon: Icons.shopping_bag_outlined,
            title: 'سلتك فارغة',
            message: 'أضف بعض المنتجات من المتجر ثم أكمل الطلب.',
            action: FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(false),
              icon: const Icon(Icons.storefront_rounded),
              label: const Text('تصفح المنتجات'),
            ),
          ),
        ],
      );
    }

    return ListView(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: padding,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'سلة التسوق',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${state.cartCount} منتج',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _CartLineCard(line: line),
          ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'المجموع الفرعي',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatPrice(state.cartSubtotal),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'يتم تأكيد الطلب بعد مراجعة المسؤول لإشعار التحويل.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () {
            HapticFeedback.selectionClick();
            Navigator.of(context).pop(true);
          },
          icon: const Icon(Icons.shopping_cart_checkout_rounded),
          label: const Text('متابعة الدفع'),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('متابعة التسوق'),
        ),
      ],
    );
  }
}

class _CartLineCard extends StatelessWidget {
  final CartLine line;

  const _CartLineCard({required this.line});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final product = line.product;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(product.emoji, style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${formatPrice(product.price)} للقطعة',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'حذف ${product.name} من السلة',
                onPressed: () {
                  HapticFeedback.lightImpact();
                  state.removeFromCart(product.id);
                },
                icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  formatPrice(line.total),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: line.quantity > 1
                          ? 'تقليل الكمية'
                          : 'إزالة من السلة',
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        state.decrement(product.id);
                      },
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 44,
                      ),
                      padding: EdgeInsets.zero,
                      iconSize: 18,
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        '${line.quantity}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'زيادة الكمية',
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        state.increment(product.id);
                      },
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 44,
                      ),
                      padding: EdgeInsets.zero,
                      iconSize: 18,
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CheckoutSheet extends StatefulWidget {
  final ScrollController scrollController;

  const CheckoutSheet({super.key, required this.scrollController});

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  final TextEditingController _referenceController = TextEditingController();
  PaymentMethod _method = PaymentMethod.fawry;
  ReceiptAttachment? _receipt;
  String? _error;

  @override
  void dispose() {
    _referenceController.dispose();
    super.dispose();
  }

  String get _reference {
    final typed = _referenceController.text.trim();
    if (typed.isNotEmpty) {
      return typed;
    }
    final receipt = _receipt;
    if (receipt != null) {
      return receipt.reference;
    }
    return defaultReceiptReference(_method, 0);
  }

  void _selectMethod(PaymentMethod method) {
    if (_method == method) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _method = method;
      final receipt = _receipt;
      if (receipt != null && _referenceController.text.trim().isEmpty) {
        _receipt = ReceiptAttachment(
          variant: receipt.variant,
          reference: defaultReceiptReference(method, receipt.variant),
        );
      }
    });
  }

  Future<void> _pickReceipt() async {
    final state = AppScope.of(context);
    final variant = await Navigator.of(context).push<int>(
      MaterialPageRoute<int>(
        fullscreenDialog: true,
        builder: (_) => ReceiptPickerPage(
          method: _method,
          amount: state.cartSubtotal,
          selectedVariant: _receipt?.variant,
        ),
      ),
    );
    if (variant == null || !mounted) {
      return;
    }
    setState(() {
      _receipt = ReceiptAttachment(
        variant: variant,
        reference: defaultReceiptReference(_method, variant),
      );
      _error = null;
    });
  }

  void _submit() {
    final receipt = _receipt;
    if (receipt == null) {
      HapticFeedback.heavyImpact();
      setState(() {
        _error = 'أرفق صورة إشعار التحويل أولاً ليتمكن المسؤول من مراجعة الطلب.';
      });
      return;
    }
    HapticFeedback.mediumImpact();
    final state = AppScope.of(context);
    final order = state.placeOrder(
      method: _method,
      receipt: ReceiptAttachment(
        variant: receipt.variant,
        reference: _reference,
      ),
    );
    Navigator.of(context).pop(order);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final lines = state.cartLines;
    final total = state.cartSubtotal;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return ListView(
      controller: widget.scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, 0, 16, 24 + bottomInset),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'إتمام الطلب',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'راجع المنتجات، اختر طريقة الدفع، ثم أرفق إشعار التحويل.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              formatPrice(total),
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _CheckoutSection(
          title: 'ملخص الطلب',
          child: Column(
            children: [
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          '${line.product.emoji} ${line.product.name} × ${line.quantity}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.35,
                          ),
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
              const Divider(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'الإجمالي المطلوب تحويله',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatPrice(total),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _CheckoutSection(
          title: 'طريقة الدفع',
          subtitle: 'اختر الخدمة التي حوّلت من خلالها ثم راجع بيانات التحويل.',
          child: Column(
            children: [
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _PaymentOption(
                        method: PaymentMethod.fawry,
                        selected: _method == PaymentMethod.fawry,
                        onTap: () => _selectMethod(PaymentMethod.fawry),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _PaymentOption(
                        method: PaymentMethod.mycash,
                        selected: _method == PaymentMethod.mycash,
                        onTap: () => _selectMethod(PaymentMethod.mycash),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: scheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_method.accountLabel}: ${_method.accountValue}',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: scheme.onSecondaryContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _method.instruction,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSecondaryContainer,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _CheckoutSection(
          title: 'إشعار التحويل',
          subtitle:
              'أرفق صورة الإشعار حتى يتمكن المسؤول من التحقق من عملية الدفع.',
          child: Column(
            children: [
              if (_receipt == null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 34,
                        color: scheme.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'لم يتم إرفاق صورة الإشعار بعد',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'اختر صورة توضيحية من المعرض لمحاكاة إشعار التحويل.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _pickReceipt,
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('اختيار صورة الإشعار'),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                ReceiptPreview(
                  method: _method,
                  variant: _receipt!.variant,
                  reference: _reference,
                  amount: total,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _pickReceipt,
                      icon: const Icon(Icons.swap_horiz_rounded),
                      label: const Text('تغيير الصورة'),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _receipt = null;
                        });
                      },
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('إزالة'),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _referenceController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'الرقم المرجعي (اختياري)',
                  hintText: 'مثال: FW-482913',
                  prefixIcon: Icon(Icons.tag_rounded),
                ),
                onChanged: (_) {
                  if (_receipt != null) {
                    setState(() {});
                  }
                },
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Container(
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
                  child: Text(
                    _error!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onErrorContainer,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.send_rounded),
          label: const Text('إرسال الطلب للموافقة'),
        ),
        const SizedBox(height: 8),
        Text(
          'لن يُخصم أي مبلغ إضافي. تُراجع الطلبات من قبل المسؤول قبل التأكيد.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _CheckoutSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const _CheckoutSection({required this.title, this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isFawry = method == PaymentMethod.fawry;
    final background = selected
        ? (isFawry ? scheme.primaryContainer : scheme.tertiaryContainer)
        : scheme.surfaceContainerHighest.withValues(alpha: 0.55);
    final foreground = selected
        ? (isFawry ? scheme.onPrimaryContainer : scheme.onTertiaryContainer)
        : scheme.onSurface;
    final borderColor = selected
        ? (isFawry ? scheme.primary : scheme.tertiary)
        : scheme.outlineVariant.withValues(alpha: 0.55);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: selected ? 2 : 1),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  method.icon,
                  size: 26,
                  color: selected ? foreground : scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 6),
                Text(
                  method.label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  method.accountValue,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: selected ? foreground : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ReceiptPickerPage extends StatelessWidget {
  final PaymentMethod method;
  final int amount;
  final int? selectedVariant;

  const ReceiptPickerPage({
    super.key,
    required this.method,
    required this.amount,
    this.selectedVariant,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('إشعار التحويل'),
        backgroundColor: scheme.surface,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            'اختر صورة إشعار التحويل',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'اختر واحدة من الصور التوضيحية التالية. يمكنك تغييرها قبل إرسال الطلب.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          for (var variant = 0; variant < 3; variant++)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _ReceiptChoice(
                method: method,
                variant: variant,
                amount: amount,
                selected: selectedVariant == variant,
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).pop(variant);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _ReceiptChoice extends StatelessWidget {
  final PaymentMethod method;
  final int variant;
  final int amount;
  final bool selected;
  final VoidCallback onTap;

  const _ReceiptChoice({
    required this.method,
    required this.variant,
    required this.amount,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              ReceiptPreview(
                method: method,
                variant: variant,
                reference: defaultReceiptReference(method, variant),
                amount: amount,
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.add_photo_alternate_outlined,
                    size: 18,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      selected
                          ? 'الصورة المرفقة حالياً'
                          : 'اختيار الصورة ${variant + 1}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showReceiptDetailsSheet(BuildContext context, Order order) {
  return showDetentSheet<void>(
    context,
    initialSize: 0.84,
    minSize: 0.55,
    maxSize: 0.96,
    builder: (sheetContext, scrollController) {
      final theme = Theme.of(sheetContext);
      final scheme = theme.colorScheme;
      return ListView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          24 + MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'صورة إشعار التحويل',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'إغلاق',
                onPressed: () => Navigator.of(sheetContext).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          Text(
            'الإشعار المرفق مع الطلب ${order.id}.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          ReceiptPreview(
            method: order.method,
            variant: order.receiptVariant,
            reference: order.receiptReference,
            amount: order.total,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              children: [
                _DetailRow(
                  icon: Icons.person_outline_rounded,
                  label: 'المتسوق',
                  value: order.customerEmail,
                  ltrValue: true,
                ),
                const Divider(height: 20),
                _DetailRow(
                  icon: order.method.icon,
                  label: 'طريقة الدفع',
                  value: order.method.label,
                ),
                const Divider(height: 20),
                _DetailRow(
                  icon: Icons.tag_rounded,
                  label: 'الرقم المرجعي',
                  value: order.receiptReference,
                  ltrValue: true,
                ),
                const Divider(height: 20),
                _DetailRow(
                  icon: Icons.payments_outlined,
                  label: 'المبلغ المحوّل',
                  value: formatPrice(order.total),
                ),
                const Divider(height: 20),
                _DetailRow(
                  icon: Icons.schedule_rounded,
                  label: 'تاريخ الطلب',
                  value: formatDateTime(order.createdAt),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool ltrValue;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.ltrValue = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 20, color: scheme.onSurfaceVariant),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                textDirection: ltrValue ? TextDirection.ltr : null,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Future<String?> showRejectOrderSheet(BuildContext context, Order order) {
  return showDetentSheet<String>(
    context,
    initialSize: 0.72,
    minSize: 0.5,
    maxSize: 0.9,
    builder: (sheetContext, scrollController) {
      return _RejectOrderSheet(
        order: order,
        scrollController: scrollController,
      );
    },
  );
}

class _RejectOrderSheet extends StatefulWidget {
  final Order order;
  final ScrollController scrollController;

  const _RejectOrderSheet({
    required this.order,
    required this.scrollController,
  });

  @override
  State<_RejectOrderSheet> createState() => _RejectOrderSheetState();
}

class _RejectOrderSheetState extends State<_RejectOrderSheet> {
  final TextEditingController _reasonController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _submit() {
    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      HapticFeedback.heavyImpact();
      setState(() {
        _error = 'يرجى كتابة سبب الرفض ليظهر للمتسوق.';
      });
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(reason);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final order = widget.order;

    return ListView(
      controller: widget.scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.report_problem_outlined,
                color: scheme.onErrorContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'رفض الطلب ${order.id}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'سيظهر سبب الرفض للمتسوق في «طلباتي».',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'إغلاق',
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _reasonController,
          autofocus: true,
          maxLines: 3,
          maxLength: 160,
          decoration: InputDecoration(
            labelText: 'سبب الرفض',
            hintText: 'مثال: صورة الإشعار غير واضحة أو المبلغ غير مطابق.',
            errorText: _error,
            alignLabelWithHint: true,
          ),
          onChanged: (_) {
            if (_error != null) {
              setState(() {
                _error = null;
              });
            }
          },
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          icon: const Icon(Icons.cancel_outlined),
          label: const Text('تأكيد رفض الطلب'),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
      ],
    );
  }
}
