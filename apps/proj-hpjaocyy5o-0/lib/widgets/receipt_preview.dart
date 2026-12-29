import 'package:flutter/material.dart';

import '../models.dart';

class ReceiptPreview extends StatelessWidget {
  final PaymentMethod method;
  final int variant;
  final String reference;
  final int amount;
  final bool dense;

  const ReceiptPreview({
    super.key,
    required this.method,
    required this.variant,
    required this.reference,
    required this.amount,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = _ReceiptPalette.fromScheme(scheme, variant);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(dense ? 12 : 16),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(dense ? 16 : 20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: dense ? 36 : 44,
                height: dense ? 36 : 44,
                decoration: BoxDecoration(
                  color: palette.accent,
                  borderRadius: BorderRadius.circular(dense ? 11 : 14),
                ),
                child: Icon(
                  method.icon,
                  size: dense ? 20 : 24,
                  color: palette.onAccent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إشعار تحويل',
                      style: (dense
                              ? theme.textTheme.titleSmall
                              : theme.textTheme.titleMedium)
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: palette.foreground,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'عبر ${method.label}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: palette.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.check_circle_rounded,
                size: dense ? 22 : 28,
                color: palette.accent,
              ),
            ],
          ),
          SizedBox(height: dense ? 10 : 14),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: dense ? 10 : 12,
              vertical: dense ? 8 : 10,
            ),
            decoration: BoxDecoration(
              color: palette.inset,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'المبلغ المحوّل',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: palette.muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatPrice(amount),
                        style: (dense
                                ? theme.textTheme.titleSmall
                                : theme.textTheme.titleMedium)
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: palette.foreground,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الرقم المرجعي',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: palette.muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        reference,
                        textDirection: TextDirection.ltr,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: palette.foreground,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: dense ? 8 : 12),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.verified_rounded,
                    size: dense ? 15 : 17,
                    color: palette.accent,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      'تم التحويل بنجاح',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: palette.foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                dense ? 'نسخة توضيحية' : 'صورة توضيحية للإشعار',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: palette.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReceiptPalette {
  final Color background;
  final Color inset;
  final Color border;
  final Color accent;
  final Color onAccent;
  final Color foreground;
  final Color muted;

  const _ReceiptPalette({
    required this.background,
    required this.inset,
    required this.border,
    required this.accent,
    required this.onAccent,
    required this.foreground,
    required this.muted,
  });

  factory _ReceiptPalette.fromScheme(ColorScheme scheme, int variant) {
    final index = variant % 3;
    final accent = switch (index) {
      0 => scheme.primary,
      1 => scheme.tertiary,
      _ => scheme.secondary,
    };
    final onAccent = switch (index) {
      0 => scheme.onPrimary,
      1 => scheme.onTertiary,
      _ => scheme.onSecondary,
    };
    return _ReceiptPalette(
      background: Color.alphaBlend(
        accent.withValues(alpha: 0.07),
        scheme.surfaceContainerLowest,
      ),
      inset: Color.alphaBlend(
        accent.withValues(alpha: 0.10),
        scheme.surfaceContainerLowest,
      ),
      border: accent.withValues(alpha: 0.30),
      accent: accent,
      onAccent: onAccent,
      foreground: scheme.onSurface,
      muted: scheme.onSurfaceVariant,
    );
  }
}
