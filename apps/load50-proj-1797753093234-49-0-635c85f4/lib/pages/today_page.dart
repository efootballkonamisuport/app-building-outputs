import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_composer.dart';
import '../habit_store.dart';
import '../shared.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key, required this.store});

  final HabitStore store;

  void _toggleHabit(Habit habit) {
    final nowDone = store.toggleHabit(habit.id);
    if (!nowDone) {
      HapticFeedback.lightImpact();
      return;
    }
    final allDone = store.habits.isNotEmpty &&
        store.completedOn(store.selectedDate) == store.habits.length;
    if (allDone) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final date = store.selectedDate;
    final habits = store.habits;
    final done = store.completedOn(date);
    final total = habits.length;
    final isToday = store.isToday;
    final checklistTitle = isToday ? "Today's checklist" : 'Daily checklist';

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: const Text('Load 49-0'),
          actions: [
            if (!store.isToday)
              TextButton(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  store.jumpToToday();
                },
                child: const Text('Today'),
              ),
            const SizedBox(width: 8),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: [
              _DateStrip(store: store),
              const SizedBox(height: 20),
              if (habits.isNotEmpty) ...[
                _ProgressCard(
                  done: done,
                  total: total,
                  allDone: done == total,
                  isToday: isToday,
                ),
                const SizedBox(height: 24),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      checklistTitle,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$done of $total',
                    style: textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (habits.isEmpty)
                EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'A clean slate',
                  message:
                      'Add your first daily habit and start a small streak.',
                  actionLabel: 'Create a habit',
                  onAction: () => addHabitFlow(context, store),
                )
              else ...[
                for (final habit in habits) ...[
                  _HabitCheckTile(
                    habit: habit,
                    done: habit.isDone(date),
                    today: store.today,
                    onToggle: () => _toggleHabit(habit),
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => addHabitFlow(context, store),
                    icon: const Icon(Icons.add),
                    label: const Text('New habit'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DateStrip extends StatelessWidget {
  const _DateStrip({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final date = store.selectedDate;
    final days = store.weekEndingSelected;
    final total = store.habits.length;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    store.shiftDay(-1);
                  },
                  tooltip: 'Previous day',
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        relativeDayLabel(context, date, store.today),
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        MaterialLocalizations.of(context).formatMediumDate(date),
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: store.isToday
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          store.shiftDay(1);
                        },
                  tooltip: 'Next day',
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                for (final day in days)
                  Expanded(
                    child: _DayPill(
                      day: day,
                      selected: sameDay(day, date),
                      isToday: sameDay(day, store.today),
                      done: store.completedOn(day),
                      total: total,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        store.selectDate(day);
                      },
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DayPill extends StatelessWidget {
  const _DayPill({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.done,
    required this.total,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool isToday;
  final int done;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final localizations = MaterialLocalizations.of(context);
    final complete = total > 0 && done == total;
    final partial = done > 0 && !complete;
    final foreground = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
    final completionColor = selected ? scheme.onPrimary : scheme.primary;

    return Semantics(
      button: true,
      selected: selected,
      label:
          '${localizations.formatMediumDate(day)}, ${complete ? 'all habits complete' : partial ? 'some habits complete' : 'no habits complete'}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Material(
          color: selected ? scheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              constraints: const BoxConstraints(minHeight: 64),
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: isToday && !selected
                    ? Border.all(color: scheme.primary, width: 1.5)
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    localizations.narrowWeekdays[day.weekday % 7],
                    style: textTheme.labelSmall?.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${day.day}',
                    style: textTheme.titleMedium?.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 12,
                    child: complete
                        ? Icon(Icons.check, size: 12, color: completionColor)
                        : partial
                            ? Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: completionColor.withValues(alpha: 0.7),
                                  shape: BoxShape.circle,
                                ),
                              )
                            : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.done,
    required this.total,
    required this.allDone,
    required this.isToday,
  });

  final int done;
  final int total;
  final bool allDone;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final ratio = total == 0 ? 0.0 : done / total;
    final success = successColor(context);
    final accent = allDone ? success : scheme.primary;
    final title = allDone
        ? (isToday ? 'All done for today' : 'All done for that day')
        : done == 0
            ? 'A fresh start'
            : done == 1
                ? 'One down, keep going'
                : 'Keep the momentum';
    final message = total == 0
        ? 'Add a habit to begin.'
        : '$done of $total habits complete';

    final ring = SizedBox(
      width: 96,
      height: 96,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: ratio,
            strokeWidth: 10,
            strokeCap: StrokeCap.round,
            backgroundColor: scheme.surfaceContainerHighest,
            color: accent,
            semanticsLabel: 'Daily progress',
            semanticsValue: '${(ratio * 100).round()}%',
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${(ratio * 100).round()}%',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: allDone ? success : scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final details = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          message,
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        if (allDone) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, size: 20, color: success),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Every habit checked off.',
                  style: textTheme.bodySmall?.copyWith(
                    color: success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );

    return Card(
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 340) {
              return Row(
                children: [
                  ring,
                  const SizedBox(width: 20),
                  Expanded(child: details),
                ],
              );
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ring,
                const SizedBox(height: 16),
                Align(alignment: Alignment.centerLeft, child: details),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HabitCheckTile extends StatelessWidget {
  const _HabitCheckTile({
    required this.habit,
    required this.done,
    required this.today,
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final DateTime today;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final streak = habit.currentStreak(today);

    return Card(
      color: done
          ? scheme.secondaryContainer.withValues(alpha: 0.38)
          : scheme.surfaceContainerLow,
      child: CheckboxListTile(
        value: done,
        onChanged: (_) => onToggle(),
        controlAffinity: ListTileControlAffinity.trailing,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        activeColor: scheme.primary,
        checkColor: scheme.onPrimary,
        secondary: EmojiBadge(emoji: habit.emoji, color: habit.color),
        title: Text(
          habit.name,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: done ? scheme.onSurfaceVariant : scheme.onSurface,
            decoration: done ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          streakLabel(streak),
          style: textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
