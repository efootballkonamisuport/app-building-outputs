import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'habit_dates.dart';
import 'habit_form_sheet.dart';
import 'habit_tracker_controller.dart';
import 'models.dart';
import 'shared_widgets.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key, required this.controller});

  final HabitTrackerController controller;

  Future<void> _openHabitSheet(BuildContext context) async {
    final bool? saved = await showHabitFormSheet(
      context,
      controller: controller,
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Habit added to your checklist.')),
        );
    }
  }

  void _toggleHabit(BuildContext context, Habit habit) {
    final bool nowDone = controller.toggleHabit(habit.id);
    HapticFeedback.selectionClick();
    if (nowDone &&
        controller.completedCount(controller.selectedDate) ==
            controller.totalHabits) {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) {
        final List<Habit> habits = controller.habits;
        final DateTime selected = controller.selectedDate;
        final int done = controller.completedCount(selected);
        final int total = habits.length;
        final double progress = controller.progress(selected);
        final bool isToday = controller.isSelectedToday;

        return CustomScrollView(
          key: const PageStorageKey<String>('today-scroll'),
          primary: false,
          slivers: <Widget>[
            SliverAppBar.large(
              title: const Text('Today'),
              actions: <Widget>[
                if (total > 0)
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: FilledButton.icon(
                      onPressed: () => _openHabitSheet(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  _DateStrip(controller: controller),
                  const SizedBox(height: 16),
                  if (total == 0)
                    EmptyState(
                      icon: Icons.fact_check_rounded,
                      title: 'Your day starts with one small habit',
                      message:
                          'Create a habit and it will appear here as a simple daily checklist. Check it off each day to build your streak.',
                      action: FilledButton.icon(
                        onPressed: () => _openHabitSheet(context),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Create a habit'),
                      ),
                    )
                  else ...<Widget>[
                    _DailySummaryCard(
                      done: done,
                      total: total,
                      progress: progress,
                      isToday: isToday,
                      selectedDate: selected,
                      today: controller.today,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Daily checklist',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap a habit to mark it done. You can update past days too.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 12),
                    for (final Habit habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _HabitCheckTile(
                          habit: habit,
                          done: controller.isCompleted(habit.id, selected),
                          streak: controller.currentStreak(habit.id),
                          onTap: () => _toggleHabit(context, habit),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DateStrip extends StatelessWidget {
  const _DateStrip({required this.controller});

  final HabitTrackerController controller;

  @override
  Widget build(BuildContext context) {
    final List<DateTime> days = controller.recentDays;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      clipBehavior: Clip.none,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (var index = 0; index < days.length; index++) ...<Widget>[
              _DateTile(
                day: days[index],
                isToday: days[index] == controller.today,
                selected: days[index] == controller.selectedDate,
                done: controller.completedCount(days[index]),
                total: controller.totalHabits,
                onTap: () {
                  HapticFeedback.selectionClick();
                  controller.selectDate(days[index]);
                },
              ),
              if (index < days.length - 1) const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.day,
    required this.isToday,
    required this.selected,
    required this.done,
    required this.total,
    required this.onTap,
  });

  final DateTime day;
  final bool isToday;
  final bool selected;
  final int done;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool complete = total > 0 && done == total;
    final bool partial = done > 0 && !complete;
    final String status = complete
        ? ', all habits complete'
        : partial
            ? ', $done of $total habits complete'
            : '';

    return Semantics(
      button: true,
      selected: selected,
      label: '${weekdayName(day)}, ${monthName(day)} ${day.day}$status',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? scheme.primary : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected
                ? scheme.primary
                : scheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 56, minHeight: 84),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    isToday ? 'Today' : weekdayShort(day),
                    style: textTheme.labelSmall?.copyWith(
                      color:
                          selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                      fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${day.day}',
                    style: textTheme.titleLarge?.copyWith(
                      color: selected ? scheme.onPrimary : scheme.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (complete)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: selected ? scheme.onPrimary : successColor(scheme),
                    )
                  else if (partial)
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: selected ? scheme.onPrimary : scheme.primary,
                        shape: BoxShape.circle,
                      ),
                    )
                  else
                    const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DailySummaryCard extends StatelessWidget {
  const _DailySummaryCard({
    required this.done,
    required this.total,
    required this.progress,
    required this.isToday,
    required this.selectedDate,
    required this.today,
  });

  final int done;
  final int total;
  final double progress;
  final bool isToday;
  final DateTime selectedDate;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int percent = (progress * 100).round();
    final bool allDone = total > 0 && done == total;
    final String dayWord = relativeDayWord(selectedDate, today);

    final String headline;
    if (allDone) {
      headline = isToday ? 'All done for today' : 'A perfect day';
    } else if (done == 0) {
      headline = isToday ? 'A fresh start' : 'A blank page';
    } else if (progress < 0.5) {
      headline = 'A good beginning';
    } else if (progress < 1) {
      headline = 'More than halfway';
    } else {
      headline = 'Almost there';
    }

    final String detail;
    if (allDone) {
      detail = 'Every habit is checked off. Enjoy the rest of your day.';
    } else if (done == 0) {
      detail = 'Pick one small habit to begin. One check is enough to start.';
    } else {
      detail = '$done of $total habits complete for $dayWord.';
    }

    return Container(
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color:
                      allDone ? successContainerColor(scheme) : scheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  allDone ? Icons.check_rounded : Icons.today_rounded,
                  color: allDone
                      ? onSuccessContainerColor(scheme)
                      : scheme.onPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      allDone ? 'CHECKLIST COMPLETE' : 'DAILY PROGRESS',
                      style: textTheme.labelMedium?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      headline,
                      style: textTheme.titleLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor:
                        scheme.onPrimaryContainer.withValues(alpha: 0.14),
                    color: allDone ? successColor(scheme) : scheme.primary,
                    semanticsLabel: 'Daily progress',
                    semanticsValue: '$percent',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$percent%',
                style: textTheme.titleLarge?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            detail,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitCheckTile extends StatelessWidget {
  const _HabitCheckTile({
    required this.habit,
    required this.done,
    required this.streak,
    required this.onTap,
  });

  final Habit habit;
  final bool done;
  final int streak;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String streakText = streak > 0
        ? '$streak-day streak'
        : (habit.cue.isEmpty ? 'Start a streak today' : habit.cue);
    final String subtitle = habit.cue.isNotEmpty && streak > 0
        ? '${habit.cue} · $streakText'
        : streakText;

    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}. ${done ? 'Done' : 'Not done'}. $subtitle.',
      hint: 'Double tap to ${done ? 'uncheck' : 'check'} this habit.',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: done ? scheme.surfaceContainerHigh : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: done
                ? scheme.primary.withValues(alpha: 0.35)
                : scheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: <Widget>[
                HabitIconBadge(icon: habit.icon, tone: habit.tone, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: textTheme.titleMedium?.copyWith(
                          color:
                              done ? scheme.onSurfaceVariant : scheme.onSurface,
                          decoration: done ? TextDecoration.lineThrough : null,
                          decorationColor: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: done ? scheme.primary : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: done ? scheme.primary : scheme.outline,
                      width: 2,
                    ),
                  ),
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutBack,
                    scale: done ? 1 : 0,
                    child: Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: scheme.onPrimary,
                    ),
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
