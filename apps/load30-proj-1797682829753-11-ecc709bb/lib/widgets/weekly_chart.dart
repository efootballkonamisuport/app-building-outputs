import 'package:flutter/material.dart';

/// Seven slim vertical bars, one per day, with today highlighted.
class WeeklyChart extends StatelessWidget {
  const WeeklyChart({
    super.key,
    required this.values,
    required this.dayLabels,
    required this.todayIndex,
  });

  final List<double> values;
  final List<String> dayLabels;
  final int todayIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        for (var i = 0; i < values.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    height: 128,
                    child: LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints constraints) {
                        final double ratio = values[i].clamp(0.0, 1.0);
                        return Stack(
                          alignment: Alignment.bottomCenter,
                          children: <Widget>[
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: scheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                            Container(
                              width: double.infinity,
                              height: constraints.maxHeight * ratio,
                              decoration: BoxDecoration(
                                color: i == todayIndex
                                    ? scheme.primary
                                    : scheme.primary.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    dayLabels[i],
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight:
                          i == todayIndex ? FontWeight.w700 : FontWeight.w500,
                      color: i == todayIndex
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
