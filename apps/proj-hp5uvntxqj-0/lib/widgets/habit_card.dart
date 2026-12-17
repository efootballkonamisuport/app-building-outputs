import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.today,
    this.completed,
    this.subtitle,
    this.onTap,
    this.onToggle,
    this.trailing,
    this.showWeekMarks = false,
  });

  final Habit habit;
  final DateTime today;
  final bool? completed;
  final String? subtitle;
  final VoidCallback? onTap;
  final VoidCallback? onToggle;
  final Widget? trailing;
  final bool showWeekMarks;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = Color(habit.colorValue);
    final bool isDone = completed ?? habit.isCompletedOn(today);
    final int streak = habit.currentStreak(today);

    final Color baseCard = isDone && onToggle != null
        ? Color.alphaBlend(accent.withValues(alpha: 0.08), scheme.surfaceContainerLow)
        : scheme.surfaceContainerLow;

    final Widget card = Material(
      color: baseCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isDone && onToggle != null
              ? accent.withValues(alpha: 0.36)
              : scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 12, 14),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Text(
                      habit.emoji,
                      style: const TextStyle(fontSize: 24, height: 1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          habit.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: isDone && onToggle != null
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle ?? _streakLabel(streak),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onToggle != null) ...<Widget>[
                    const SizedBox(width: 10),
                    _DoneToggle(done: isDone, accent: accent),
                  ] else if (trailing != null) ...<Widget>[
                    const SizedBox(width: 4),
                    trailing!,
                  ],
                ],
              ),
              if (showWeekMarks) ...<Widget>[
                const SizedBox(height: 14),
                _WeekMarks(habit: habit, today: today),
              ],
            ],
          ),
        ),
      ),
    );

    if (onToggle != null) {
      return Semantics(
        button: onTap != null,
        toggled: isDone,
        child: card,
      );
    }
    return card;
  }

  String _streakLabel(int streak) {
    if (streak == 0) {
      return 'ابدأ سلسلتك اليوم';
    }
    if (streak == 1) {
      return 'سلسلة حالية: يوم واحد';
    }
    if (streak == 2) {
      return 'سلسلة حالية: يومان';
    }
    if (streak <= 10) {
      return 'سلسلة حالية: $streak أيام';
    }
    return 'سلسلة حالية: $streak يوماً';
  }
}

class _DoneToggle extends StatelessWidget {
  const _DoneToggle({required this.done, required this.accent});

  final bool done;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: done ? accent : accent.withValues(alpha: 0.10),
        shape: BoxShape.circle,
        border: Border.all(
          color: done ? accent : accent.withValues(alpha: 0.30),
          width: 1.5,
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (Widget child, Animation<double> animation) {
          return ScaleTransition(scale: animation, child: child);
        },
        child: Icon(
          done ? Icons.check_rounded : Icons.add_rounded,
          key: ValueKey<bool>(done),
          size: 26,
          color: done ? AppPalette.onAccent(accent) : accent,
        ),
      ),
    );
  }
}

class _WeekMarks extends StatelessWidget {
  const _WeekMarks({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = Color(habit.colorValue);
    final List<DayMark> marks = habit.weekMarks(today);

    return Row(
      children: marks.map((DayMark mark) {
        final Color dotColor;
        if (!mark.scheduled) {
          dotColor = Colors.transparent;
        } else if (mark.completed) {
          dotColor = accent;
        } else {
          dotColor = scheme.surfaceContainerHighest;
        }

        return Expanded(
          child: Column(
            children: <Widget>[
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: mark.isToday
                        ? scheme.primary
                        : mark.scheduled
                        ? scheme.outlineVariant
                        : scheme.outlineVariant.withValues(alpha: 0.45),
                    width: mark.isToday ? 2 : 1,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                weekdayShortName(mark.date.weekday),
                maxLines: 1,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: mark.isToday
                      ? scheme.primary
                      : scheme.onSurfaceVariant,
                  fontWeight: mark.isToday ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
