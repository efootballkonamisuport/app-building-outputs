import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../state/habit_store_scope.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  DateTime? _selectedDate;

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitStoreScope.of(context);
    final DateTime today = store.today;
    final DateTime selectedDate = _selectedDate ?? today;
    final List<Habit> habits = store.habits;

    if (habits.isEmpty) {
      return CustomScrollView(
        slivers: <Widget>[
          _buildAppBar(context),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: EmptyState(
                icon: Icons.fact_check_outlined,
                title: 'Your daily checklist starts here',
                message:
                    'Add a habit you want to repeat each day. It will appear on this list, ready to check off.',
                actionLabel: 'Create a habit',
                onAction: () => showHabitEditorSheet(context),
              ),
            ),
          ),
        ],
      );
    }

    final List<DateTime> week = store.lastSevenDays;
    final bool isToday = isSameDay(selectedDate, today);
    final int done = store.completedOn(selectedDate);
    final int total = habits.length;
    final double progress = total == 0 ? 0 : done / total;

    final Map<DayPart, List<Habit>> grouped = <DayPart, List<Habit>>{
      for (final DayPart part in DayPart.values)
        part: habits.where((Habit habit) => habit.part == part).toList(),
    };

    final List<Widget> children = <Widget>[
      _DateStrip(
        days: week,
        selectedDate: selectedDate,
        today: today,
        onSelected: (DateTime date) {
          HapticFeedback.selectionClick();
          setState(() => _selectedDate = date);
        },
      ),
      const SizedBox(height: 16),
      _DateHeading(
        date: selectedDate,
        today: today,
        onBackToToday: isToday
            ? null
            : () {
                HapticFeedback.selectionClick();
                setState(() => _selectedDate = null);
              },
      ),
      const SizedBox(height: 16),
      _DayProgressCard(
        done: done,
        total: total,
        progress: progress,
        isToday: isToday,
      ),
      for (final DayPart part in DayPart.values)
        if (grouped[part]!.isNotEmpty) ...<Widget>[
          _PeriodHeader(part: part, count: grouped[part]!.length),
          for (final Habit habit in grouped[part]!) ...<Widget>[
            if (habit != grouped[part]!.first) const SizedBox(height: 8),
            _ChecklistHabitTile(
              habit: habit,
              completed: store.isCompleted(habit.id, selectedDate),
              streak: store.currentStreak(habit.id),
              showStreak: isToday,
              onToggle: () {
                final bool wasCompleted = store.isCompleted(
                  habit.id,
                  selectedDate,
                );
                store.toggleCompletion(habit.id, selectedDate);
                if (wasCompleted) {
                  HapticFeedback.selectionClick();
                } else {
                  HapticFeedback.mediumImpact();
                }
              },
            ),
          ],
        ],
      const SizedBox(height: 24),
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: () => showHabitEditorSheet(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add a habit'),
        ),
      ),
    ];

    return CustomScrollView(
      slivers: <Widget>[
        _buildAppBar(context),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(children: children),
        ),
      ],
    );
  }

  SliverAppBar _buildAppBar(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SliverAppBar.large(
      pinned: true,
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: const Text('Checklist'),
    );
  }
}

class _DateStrip extends StatelessWidget {
  const _DateStrip({
    required this.days,
    required this.selectedDate,
    required this.today,
    required this.onSelected,
  });

  final List<DateTime> days;
  final DateTime selectedDate;
  final DateTime today;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final double stripHeight =
        50 + scaler.scale(12) * 1.4 + scaler.scale(16) * 1.35;

    return SizedBox(
      height: stripHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: days.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final DateTime date = days[index];
          final bool selected = isSameDay(date, selectedDate);
          final bool isToday = isSameDay(date, today);
          final String weekday = weekdayInitials[date.weekday - 1];
          final String weekdayLabel = weekdayNames[date.weekday - 1];

          return Semantics(
            button: true,
            selected: selected,
            label: '${isToday ? 'Today, ' : ''}$weekdayLabel, ${date.day}',
            child: ExcludeSemantics(
              child: SizedBox(
                width: 58,
                child: Material(
                  color: selected ? scheme.primary : scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onSelected(date),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isToday && !selected
                              ? scheme.primary
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 4,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            weekday,
                            style: textTheme.labelMedium?.copyWith(
                              color: selected
                                  ? scheme.onPrimary
                                  : scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${date.day}',
                            style: textTheme.titleMedium?.copyWith(
                              color: selected
                                  ? scheme.onPrimary
                                  : scheme.onSurface,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isToday
                                  ? (selected
                                      ? scheme.onPrimary
                                      : scheme.primary)
                                  : Colors.transparent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DateHeading extends StatelessWidget {
  const _DateHeading({
    required this.date,
    required this.today,
    required this.onBackToToday,
  });

  final DateTime date;
  final DateTime today;
  final VoidCallback? onBackToToday;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String fullDate =
        MaterialLocalizations.of(context).formatFullDate(date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          relativeDayName(date, today),
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          fullDate,
          style: textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (onBackToToday != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: TextButton.icon(
              onPressed: onBackToToday,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 44),
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              icon: const Icon(Icons.today_rounded, size: 18),
              label: const Text('Back to today'),
            ),
          ),
      ],
    );
  }
}

class _DayProgressCard extends StatelessWidget {
  const _DayProgressCard({
    required this.done,
    required this.total,
    required this.progress,
    required this.isToday,
  });

  final int done;
  final int total;
  final double progress;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool allDone = total > 0 && done == total;
    final String message;
    if (allDone) {
      message = 'All done. Enjoy the rest of your day.';
    } else if (done == 0) {
      message = 'Pick one small win to start.';
    } else if (progress >= 0.5) {
      message = 'More than halfway there. Keep going.';
    } else {
      message = 'Every check-in adds up.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      isToday ? "Today's progress" : 'Daily progress',
                      style: textTheme.titleMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${(progress * 100).round()}%',
                      style: textTheme.displaySmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  allDone
                      ? Icons.celebration_rounded
                      : Icons.track_changes_rounded,
                  color: scheme.onPrimary,
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$done of $total habits checked off',
            style: textTheme.bodyLarge?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            color: scheme.primary,
            backgroundColor: scheme.onPrimaryContainer.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
          ),
        ],
      ),
    );
  }
}

class _PeriodHeader extends StatelessWidget {
  const _PeriodHeader({required this.part, required this.count});

  final DayPart part;
  final int count;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Row(
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: Icon(part.icon, size: 18, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(width: 8),
          Text(
            part.label,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Divider(
              color: scheme.outlineVariant.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$count',
            style: textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistHabitTile extends StatelessWidget {
  const _ChecklistHabitTile({
    required this.habit,
    required this.completed,
    required this.streak,
    required this.showStreak,
    required this.onToggle,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final bool showStreak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppSemanticColors semantic = AppSemanticColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color foreground =
        completed ? semantic.onSuccessContainer : scheme.onSurface;
    final Color secondary =
        completed ? semantic.onSuccessContainer : scheme.onSurfaceVariant;
    final String status = completed ? 'Done' : 'Not checked';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color:
            completed ? semantic.successContainer : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
            child: Row(
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color:
                        completed ? semantic.success : scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    habit.icon,
                    size: 24,
                    color: completed
                        ? semantic.onSuccess
                        : scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: textTheme.titleMedium?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 4,
                        runSpacing: 2,
                        children: <Widget>[
                          Icon(
                            completed
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 16,
                            color: secondary,
                          ),
                          Text(
                            status,
                            style: textTheme.labelMedium?.copyWith(
                              color: secondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (showStreak && streak > 0)
                            Text(
                              '· $streak-day streak',
                              style: textTheme.labelMedium?.copyWith(
                                color: secondary,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Checkbox(
                  value: completed,
                  onChanged: (_) => onToggle(),
                  semanticLabel: completed
                      ? 'Mark ${habit.name} as not done'
                      : 'Mark ${habit.name} as done',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
