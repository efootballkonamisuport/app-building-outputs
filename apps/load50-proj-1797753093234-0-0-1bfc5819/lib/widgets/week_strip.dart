import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../utils/date_labels.dart';

class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.days, required this.today});

  final List<DayProgress> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (final day in days)
          Expanded(
            child: _DayCell(
              day: day,
              isToday: DateUtils.isSameDay(day.date, today),
            ),
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.isToday});

  final DayProgress day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final complete = day.isComplete;
    final partial = day.completed > 0;
    final background = complete
        ? scheme.primary
        : partial
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest;
    final foreground = complete
        ? scheme.onPrimary
        : partial
            ? scheme.onPrimaryContainer
            : scheme.onSurfaceVariant;

    return Semantics(
      label:
          '${weekdayLong(day.date)} ${monthDay(day.date)}: ${day.completed} of ${day.total} habits done',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            weekdayInitial(day.date),
            maxLines: 1,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(14),
              border:
                  isToday ? Border.all(color: scheme.primary, width: 2) : null,
            ),
            child: Text(
              '${day.date.day}',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: foreground,
                  ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 14,
            child: complete
                ? Icon(Icons.check_rounded, size: 14, color: scheme.primary)
                : null,
          ),
        ],
      ),
    );
  }
}
