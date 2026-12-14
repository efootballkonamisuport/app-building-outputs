import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _openAddHabit() async {
    final draft = await showModalBottomSheet<HabitDraft>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const AddHabitSheet(),
    );
    if (draft != null) {
      _store.addHabit(
        name: draft.name,
        emoji: draft.emoji,
        color: draft.color,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Tracker'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddHabit,
        icon: const Icon(Icons.add),
        label: const Text('New habit'),
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          return Column(
            children: <Widget>[
              _Header(store: _store),
              Expanded(
                child: _store.isEmpty
                    ? _EmptyState(onAdd: _openAddHabit)
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: _store.habits.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final habit = _store.habits[index];
                          return _HabitCard(habit: habit, store: _store);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = store.progress;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Card(
        elevation: 0,
        color: scheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _friendlyDate(store.today),
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      store.message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${store.completedToday} of ${store.total} done today',
                      style: theme.textTheme.labelLarge
                          ?.copyWith(color: scheme.onPrimaryContainer),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 8,
                      backgroundColor:
                          scheme.onPrimaryContainer.withValues(alpha: 0.15),
                      color: scheme.primary,
                    ),
                    Center(
                      child: Text(
                        '${(progress * 100).round()}%',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _friendlyDate(DateTime day) {
    const List<String> weekdays = <String>[
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${weekdays[day.weekday - 1]}, ${months[day.month - 1]} ${day.day}';
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({required this.habit, required this.store});

  final Habit habit;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final doneToday = habit.isCompletedOn(store.today);
    final streak = habit.streak(store.today);
    final streakText = streak == 0
        ? 'No streak yet'
        : streak == 1
            ? '1-day streak'
            : '$streak-day streak';

    return Dismissible(
      key: ValueKey<String>(habit.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: scheme.error,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline, color: scheme.onError),
      ),
      onDismissed: (_) {
        final messenger = ScaffoldMessenger.of(context);
        store.removeHabit(habit.id);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Removed "${habit.name}"'),
              action: SnackBarAction(
                label: 'Undo',
                onPressed: () => store.restoreHabit(habit),
              ),
            ),
          );
      },
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: habit.color.withValues(alpha: 0.16),
                    child: Text(
                      habit.emoji,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          habit.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.local_fire_department,
                              size: 14,
                              color: streak > 0
                                  ? Colors.orange
                                  : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              streakText,
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => store.toggle(habit, store.today),
                    tooltip: doneToday ? 'Mark not done' : 'Mark done',
                    iconSize: 30,
                    icon: Icon(
                      doneToday
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: doneToday ? habit.color : scheme.outline,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  for (var i = 6; i >= 0; i--)
                    _DayDot(
                      habit: habit,
                      day: daysAgo(store.today, i),
                      isToday: i == 0,
                      store: store,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.habit,
    required this.day,
    required this.isToday,
    required this.store,
  });

  final Habit habit;
  final DateTime day;
  final bool isToday;
  final HabitStore store;

  static const List<String> _labels = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final completed = habit.isCompletedOn(day);
    final fill = habit.color;
    final onFill = fill.computeLuminance() > 0.5 ? Colors.black : Colors.white;

    return Semantics(
      label: 'Day ${day.day}',
      button: true,
      child: InkResponse(
        radius: 22,
        onTap: () => store.toggle(habit, day),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                _labels[day.weekday - 1],
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 3),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: completed ? fill : Colors.transparent,
                  border: Border.all(
                    width: isToday ? 2 : 1,
                    color: isToday
                        ? scheme.primary
                        : completed
                            ? fill
                            : scheme.outlineVariant,
                  ),
                ),
                child: Center(
                  child: completed
                      ? Icon(Icons.check, size: 16, color: onFill)
                      : Text(
                          '${day.day}',
                          style: TextStyle(
                            fontSize: 10,
                            color: isToday
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.checklist_rtl, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text('No habits yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Add your first habit and start checking off your days.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Create a habit'),
            ),
          ],
        ),
      ),
    );
  }
}
