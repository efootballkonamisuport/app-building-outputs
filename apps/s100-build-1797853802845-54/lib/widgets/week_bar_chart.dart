import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';

class WeekBarChart extends StatelessWidget {
  const WeekBarChart({
    super.key,
    required this.store,
    required this.days,
  });

  final HabitStore store;
  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());

    return Semantics(
      label: 'Weekly completion chart',
      child: SizedBox(
        height: 160,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final day in days)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _DayBar(
                    ratio: store.completionOn(day),
                    label: weekdayInitial(day),
                    isToday: DateUtils.isSameDay(day, today),
                    completed: store.completedOn(day),
                    total: store.total,
                    dayName: shortWeekday(day),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.ratio,
    required this.label,
    required this.isToday,
    required this.completed,
    required this.total,
    required this.dayName,
  });

  final double ratio;
  final String label;
  final bool isToday;
  final int completed;
  final int total;
  final String dayName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = SemanticColors.of(context);
    final isFull = ratio >= 0.999 && total > 0;
    final color = isFull
        ? semantic.success
        : isToday
            ? scheme.primary
            : scheme.primary.withValues(alpha: 0.32);

    return Semantics(
      label: '$dayName, $completed of $total habits complete',
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxBar = constraints.maxHeight - 4;
                final target = (ratio.clamp(0.0, 1.0) * maxBar).clamp(
                  4.0,
                  maxBar,
                );
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: target),
                  duration: const Duration(milliseconds: 650),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 28),
                        child: Container(
                          width: double.infinity,
                          height: value,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: isToday ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
