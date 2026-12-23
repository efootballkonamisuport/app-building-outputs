import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.onSurface),
          ),
        ),
        if (trailing != null) ...<Widget>[
          const SizedBox(width: 12),
          trailing!,
        ],
      ],
    );
  }
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.radius = 22,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final double radius;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class HabitIconBadge extends StatelessWidget {
  const HabitIconBadge({
    super.key,
    required this.habit,
    this.size = 48,
  });

  final Habit habit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final safeIndex = habit.iconIndex.clamp(0, habitIconOptions.length - 1);
    final option = habitIconOptions[safeIndex];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: HabitPalette.softBackground(habit.colorIndex, brightness),
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      alignment: Alignment.center,
      child: Icon(
        option.icon,
        size: size * 0.54,
        color: HabitPalette.foreground(habit.colorIndex, brightness),
      ),
    );
  }
}

class TonalIcon extends StatelessWidget {
  const TonalIcon({
    super.key,
    required this.icon,
    required this.background,
    required this.foreground,
    this.size = 40,
    this.iconSize,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final double size;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: iconSize ?? size * 0.55, color: foreground),
    );
  }
}

class MetaLabel extends StatelessWidget {
  const MetaLabel({
    super.key,
    required this.icon,
    required this.label,
    this.color,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color? color;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = color ?? theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 15, color: iconColor ?? textColor),
        const SizedBox(width: 4),
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: textColor)),
      ],
    );
  }
}

class PercentText extends StatelessWidget {
  const PercentText({
    super.key,
    required this.percent,
    this.style,
  });

  final int percent;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text('$percent%', style: style),
    );
  }
}

class CalmEmptyCard extends StatelessWidget {
  const CalmEmptyCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 26),
      radius: 26,
      child: Column(
        children: <Widget>[
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 34, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (action != null) ...<Widget>[
            const SizedBox(height: 22),
            SizedBox(width: double.infinity, child: action),
          ],
        ],
      ),
    );
  }
}

class WeekOverviewCard extends StatelessWidget {
  const WeekOverviewCard({
    super.key,
    required this.controller,
    required this.today,
  });

  final HabitController controller;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final weekStart = addDays(
      today,
      -((today.weekday - DateTime.saturday + 7) % 7),
    );
    final days = List<DateTime>.generate(7, (index) => addDays(weekStart, index));
    var weekCompletions = 0;
    for (final day in days) {
      if (!day.isAfter(today)) {
        weekCompletions += controller.dayProgress(day).completed;
      }
    }

    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      radius: 24,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'هذا الأسبوع',
                    style: theme.textTheme.titleSmall?.copyWith(color: scheme.onSurface),
                  ),
                ),
                Text(
                  '$weekCompletions إنجازاً',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              for (final day in days)
                Expanded(child: _WeekDayCell(controller: controller, day: day, today: today)),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekDayCell extends StatelessWidget {
  const _WeekDayCell({
    required this.controller,
    required this.day,
    required this.today,
  });

  final HabitController controller;
  final DateTime day;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = controller.dayProgress(day);
    final isToday = isSameDay(day, today);
    final isFuture = day.isAfter(today);

    final Color foreground;
    if (isToday) {
      foreground = scheme.onPrimary;
    } else if (isFuture) {
      foreground = scheme.onSurfaceVariant.withValues(alpha: 0.6);
    } else {
      foreground = scheme.onSurface;
    }

    Widget dot;
    if (isFuture) {
      dot = const SizedBox(width: 6, height: 6);
    } else if (progress.ratio >= 1 && progress.scheduled > 0) {
      dot = Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: isToday ? scheme.onPrimary : scheme.primary,
          shape: BoxShape.circle,
        ),
      );
    } else if (progress.completed > 0) {
      dot = Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isToday ? scheme.onPrimary : scheme.primary,
            width: 1.6,
          ),
        ),
      );
    } else {
      dot = Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: isToday
              ? scheme.onPrimary.withValues(alpha: 0.4)
              : scheme.outlineVariant.withValues(alpha: 0.8),
          shape: BoxShape.circle,
        ),
      );
    }

    final semanticStatus = isFuture
        ? 'قادم'
        : '${progress.completed} من ${progress.scheduled}';

    return Semantics(
      label: '${weekdayName(day.weekday)} ${day.day}: $semanticStatus',
      child: ExcludeSemantics(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isToday ? scheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: <Widget>[
              Text(
                weekdayLetter(day.weekday),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isToday
                      ? scheme.onPrimary.withValues(alpha: 0.9)
                      : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${day.day}',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              dot,
            ],
          ),
        ),
      ),
    );
  }
}
