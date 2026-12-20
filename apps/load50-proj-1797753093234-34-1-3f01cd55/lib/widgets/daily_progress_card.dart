import 'package:flutter/material.dart';

import '../theme.dart';

/// Hero card that shows how much of today's checklist is complete.
class DailyProgressCard extends StatelessWidget {
  const DailyProgressCard({
    super.key,
    required this.done,
    required this.total,
  });

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fraction = total == 0 ? 0.0 : done / total;
    final allDone = total > 0 && done == total;
    final ringColor = allDone ? scheme.success : scheme.primary;

    final String headline;
    final String support;
    if (total == 0) {
      headline = 'A fresh start';
      support = 'Add a habit to begin your daily checklist.';
    } else if (allDone) {
      headline = 'All done for today';
      support = 'Every habit checked. Enjoy the rest of your day.';
    } else if (done == 0) {
      headline = 'A fresh day';
      support = 'Check off your first habit to build momentum.';
    } else {
      headline = '$done of $total habits done';
      support = '${total - done} to go. Keep it steady.';
    }

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: <Widget>[
            SizedBox(
              width: 136,
              height: 136,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: fraction,
                      strokeWidth: 12,
                      strokeCap: StrokeCap.round,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: ringColor,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${(fraction * 100).round()}%',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: ringColor,
                          ),
                        ),
                      ),
                      Text(
                        'complete',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              headline,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              support,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
