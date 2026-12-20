import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../utils/date_labels.dart';

class WeekBars extends StatelessWidget {
  const WeekBars({super.key, required this.days, required this.today});

  final List<DayProgress> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 168,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final day in days)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: _Bar(
                  day: day,
                  isToday: DateUtils.isSameDay(day.date, today),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.day, required this.isToday});

  final DayProgress day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final hasData = day.total > 0;
    final heightFactor = hasData ? day.fraction.clamp(0.08, 1.0) : 0.05;
    final barColor = day.completed == 0
        ? scheme.surfaceContainerHighest
        : isToday
            ? scheme.primary
            : scheme.primary.withValues(alpha: 0.72);

    return Semantics(
      label:
          '${weekdayLong(day.date)}: ${day.completed} of ${day.total} habits done',
      child: Column(
        children: <Widget>[
          SizedBox(
            height: 20,
            child: day.isComplete
                ? Icon(Icons.check_rounded, size: 18, color: scheme.primary)
                : Text(
                    '${day.completed}',
                    maxLines: 1,
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: heightFactor,
                widthFactor: 0.58,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            weekdayInitial(day.date),
            maxLines: 1,
            style: textTheme.labelSmall?.copyWith(
              color: isToday ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
