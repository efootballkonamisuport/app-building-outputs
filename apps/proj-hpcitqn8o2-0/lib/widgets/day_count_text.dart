import 'package:flutter/material.dart';

import '../l10n.dart';

class DayCountText extends StatelessWidget {
  const DayCountText({
    super.key,
    required this.count,
    required this.unit,
    required this.l10n,
    this.compact = false,
    this.numberColor,
    this.unitColor,
    this.alignment = AlignmentDirectional.centerStart,
  });

  final int count;
  final String unit;
  final L10n l10n;
  final bool compact;
  final Color? numberColor;
  final Color? unitColor;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final numberStyle = (compact
            ? textTheme.displaySmall
            : textTheme.displayLarge)
        ?.copyWith(
          fontWeight: FontWeight.w800,
          height: 1,
          letterSpacing: compact ? -0.5 : -1,
          color: numberColor ?? scheme.onSurface,
        );
    final unitStyle = (compact ? textTheme.titleMedium : textTheme.titleLarge)
        ?.copyWith(
          fontWeight: FontWeight.w600,
          height: 1.2,
          color: unitColor ?? scheme.onSurfaceVariant,
        );

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: Text.rich(
        TextSpan(
          children: <InlineSpan>[
            TextSpan(text: l10n.formatNumber(count), style: numberStyle),
            const TextSpan(text: '  '),
            TextSpan(text: unit, style: unitStyle),
          ],
        ),
        maxLines: 1,
        softWrap: false,
      ),
    );
  }
}
