import 'package:flutter/material.dart';

import 'habits.dart';

const List<String> _months = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _weekdays = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdayShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

String _fullDate(DateTime date) {
  final year = date.year == DateTime.now().year ? '' : ', ${date.year}';
  return '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} '
      '${date.day}$year';
}

String _monthAndYear(DateTime date) =>
    '${_months[date.month - 1]} ${date.year}';

class HabitHomeScreen extends StatelessWidget {
  const HabitHomeScreen({super.key, required this.tracker});

  final HabitTracker tracker;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('habit-tracker-home'),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-habit-button'),
        onPressed: () => _openAddHabit(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New habit'),
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: tracker,
          builder: (context, _) {
            final theme = Theme.of(context);
            final colors = theme.colorScheme;
            final selected = tracker.selectedDate;
            final habits = tracker.habitsFor(selected);
            final completed = tracker.completedCountFor(selected);
            final progress = habits.isEmpty ? 0.0 : completed / habits.length;
            final remaining = habits.length - completed;

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 112),
              children: <Widget>[
                _Header(
                  isViewingToday: tracker.isViewingToday,
                  onGoToToday: tracker.goToToday,
                ),
                const SizedBox(height: 26),
                Text(
                  tracker.isViewingToday
                      ? "Today's checklist"
                      : 'Daily checklist',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.7,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _fullDate(selected),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                _ProgressCard(
                  progress: progress,
                  completed: completed,
                  total: habits.length,
                  streak: tracker.bestCurrentStreak,
                  remaining: remaining,
                ),
                const SizedBox(height: 22),
                _WeekStrip(tracker: tracker),
                const SizedBox(height: 25),
                Row(
                  children: <Widget>[
                    Text(
                      'Habits',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${habits.length}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSecondaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (habits.isNotEmpty)
                      Text(
                        '$completed done',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (habits.isEmpty)
                  _EmptyState(onAddHabit: () => _openAddHabit(context))
                else
                  for (final habit in habits)
                    _HabitTile(
                      habit: habit,
                      date: selected,
                      onToggle: () =>
                          tracker.toggleHabit(habit.id, selected),
                      onDelete: () => _confirmDelete(context, habit),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _openAddHabit(BuildContext context) async {
    final draft = await showModalBottomSheet<_HabitDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _AddHabitSheet(),
    );
    if (draft != null) {
      tracker.addHabit(name: draft.name, emoji: draft.emoji);
      tracker.goToToday();
    }
  }

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            '"${habit.name}" and its check-in history will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !context.mounted) {
      return;
    }

    final index = tracker.removeHabit(habit.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => tracker.restoreHabit(habit, index),
          ),
        ),
      );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.isViewingToday,
    required this.onGoToToday,
  });

  final bool isViewingToday;
  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: <Widget>[
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            Icons.eco_rounded,
            color: colors.onPrimary,
            size: 26,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Bound',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'Small steps, every day.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (!isViewingToday)
          FilledButton.tonalIcon(
            onPressed: onGoToToday,
            icon: const Icon(Icons.today_rounded, size: 18),
            label: const Text('Today'),
          ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.progress,
    required this.completed,
    required this.total,
    required this.streak,
    required this.remaining,
  });

  final double progress;
  final int completed;
  final int total;
  final int streak;
  final int remaining;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final String title;
    final String subtitle;
    if (total == 0) {
      title = 'Build your first habit';
      subtitle = 'Add one small thing to focus on today.';
    } else if (remaining == 0) {
      title = 'All $total complete';
      subtitle = 'That is how streaks are built. Nice work.';
    } else {
      title = '$completed of $total complete';
      subtitle = '$remaining left on your checklist.';
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: colors.primary.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 76,
            height: 76,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 8,
                    strokeCap: StrokeCap.round,
                    backgroundColor:
                        colors.surface.withValues(alpha: 0.72),
                    color: colors.primary,
                  ),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onPrimaryContainer.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.local_fire_department_rounded,
                      size: 17,
                      color: colors.tertiary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        streak == 0
                            ? 'Start a streak today'
                            : '$streak-day streak',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.tracker});

  final HabitTracker tracker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = dateOnly(DateTime.now());
    final selected = tracker.selectedDate;
    final weekStart = selected.subtract(Duration(days: selected.weekday - 1));
    final currentWeekStart = today.subtract(Duration(days: today.weekday - 1));
    final canGoForward = weekStart.isBefore(currentWeekStart);

    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              _monthAndYear(weekStart),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: 'Previous week',
              onPressed: () => tracker.shiftWeek(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: 'Next week',
              onPressed:
                  canGoForward ? () => tracker.shiftWeek(1) : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        Row(
          children: <Widget>[
            for (var i = 0; i < 7; i++)
              Expanded(
                child: _DayCell(
                  date: weekStart.add(Duration(days: i)),
                  today: today,
                  selectedDate: selected,
                  isComplete: tracker.isDayComplete(
                    weekStart.add(Duration(days: i)),
                  ),
                  onTap: () => tracker.selectDate(
                    weekStart.add(Duration(days: i)),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.today,
    required this.selectedDate,
    required this.isComplete,
    required this.onTap,
  });

  final DateTime date;
  final DateTime today;
  final DateTime selectedDate;
  final bool isComplete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSelected = isSameDay(date, selectedDate);
    final isToday = isSameDay(date, today);
    final isFuture = date.isAfter(today);
    final TextDecoration decoration = isComplete && !isSelected
        ? TextDecoration.underline
        : TextDecoration.none;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: isFuture ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(
            children: <Widget>[
              Text(
                _weekdayShort[date.weekday - 1].substring(0, 1),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isSelected ? colors.primary : colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? colors.primary
                      : isToday
                          ? colors.primaryContainer.withValues(alpha: 0.55)
                          : Colors.transparent,
                  borderRadius: BorderRadius.circular(13),
                  border: isToday && !isSelected
                      ? Border.all(
                          color: colors.primary.withValues(alpha: 0.45),
                        )
                      : null,
                ),
                child: Text(
                  '${date.day}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: isSelected
                        ? colors.onPrimary
                        : isFuture
                            ? colors.outlineVariant
                            : colors.onSurface,
                    fontWeight:
                        isToday ? FontWeight.w800 : FontWeight.w500,
                    decoration: decoration,
                    decorationColor: colors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isComplete ? colors.primary : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({
    required this.habit,
    required this.date,
    required this.onToggle,
    required this.onDelete,
  });

  final Habit habit;
  final DateTime date;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final completed = habit.isCompletedOn(date);
    final streak = habit.streak();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: completed
            ? colors.primaryContainer.withValues(alpha: 0.5)
            : colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: completed
                ? colors.primary.withValues(alpha: 0.28)
                : colors.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
            child: Row(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.surface.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    habit.emoji,
                    style: const TextStyle(fontSize: 23),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration: completed
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          color: completed
                              ? colors.onSurfaceVariant
                              : colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 14,
                            color: streak > 0
                                ? colors.tertiary
                                : colors.outline,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              streak > 0
                                  ? '$streak-day streak'
                                  : 'Check in to start a streak',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Habit options',
                  onSelected: (value) {
                    if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (_) => const <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.delete_outline_rounded),
                          SizedBox(width: 8),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
                Checkbox(
                  value: completed,
                  onChanged: (_) => onToggle(),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAddHabit});

  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        children: <Widget>[
          const Text('🎯', style: TextStyle(fontSize: 38)),
          const SizedBox(height: 12),
          Text(
            'A blank slate',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Add your first habit and start checking off your days.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onAddHabit,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add a habit'),
          ),
        ],
      ),
    );
  }
}

class _HabitDraft {
  const _HabitDraft({required this.name, required this.emoji});

  final String name;
  final String emoji;
}

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet();

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  static const List<String> _emojis = <String>[
    '💧',
    '📚',
    '🏃',
    '🧘',
    '🥗',
    '💤',
    '🎯',
    '✍️',
    '🎸',
    '🧹',
    '☀️',
    '💊',
  ];

  final TextEditingController _controller = TextEditingController();
  String _selectedEmoji = '🎯';

  bool get _canSubmit => _controller.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleTextChange);
  }

  void _handleTextChange() => setState(() {});

  @override
  void dispose() {
    _controller
      ..removeListener(_handleTextChange)
      ..dispose();
    super.dispose();
  }

  void _submit() {
    if (!_canSubmit) {
      return;
    }
    Navigator.of(context).pop(
      _HabitDraft(name: _controller.text.trim(), emoji: _selectedEmoji),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'New habit',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Choose something small you can repeat every day.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Read 10 pages',
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Pick an icon',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final emoji in _emojis)
                ChoiceChip(
                  label: Text(
                    emoji,
                    style: const TextStyle(fontSize: 20),
                  ),
                  selected: _selectedEmoji == emoji,
                  showCheckmark: false,
                  onSelected: (_) =>
                      setState(() => _selectedEmoji = emoji),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: _canSubmit ? _submit : null,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add habit'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
