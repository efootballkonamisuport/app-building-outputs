import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_dialog.dart';
import '../widgets/habit_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final HabitStore _store = HabitStore();
  int _filter = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _store.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _store.syncDay();
    }
  }

  Future<void> _openAddHabit() async {
    final NewHabit? draft = await showDialog<NewHabit>(
      context: context,
      builder: (BuildContext context) => const AddHabitDialog(),
    );
    if (draft != null) {
      _store.addHabit(draft.name, draft.emoji);
    }
  }

  Future<void> _confirmReset() async {
    final bool? shouldReset = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Reset today?'),
        content: const Text('All habits will be marked as not done.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (shouldReset ?? false) {
      _store.resetToday();
    }
  }

  List<Habit> _visibleHabits(List<Habit> habits) {
    if (_filter == 1) {
      return habits.where((Habit habit) => !habit.doneToday).toList();
    }
    if (_filter == 2) {
      return habits.where((Habit habit) => habit.doneToday).toList();
    }
    return habits;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final List<Habit> habits = _visibleHabits(_store.habits);
        final bool hasHabits = _store.habits.isNotEmpty;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text("Today's Habits"),
                Text(
                  _formatDate(DateTime.now()),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            actions: <Widget>[
              IconButton(
                tooltip: 'Reset today',
                onPressed: _store.completed > 0 ? _confirmReset : null,
                icon: const Icon(Icons.restart_alt),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddHabit,
            icon: const Icon(Icons.add),
            label: const Text('New habit'),
          ),
          body: SafeArea(
            child: Column(
              children: <Widget>[
                _ProgressCard(store: _store),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: const <ButtonSegment<int>>[
                      ButtonSegment<int>(value: 0, label: Text('All')),
                      ButtonSegment<int>(value: 1, label: Text('To do')),
                      ButtonSegment<int>(value: 2, label: Text('Done')),
                    ],
                    selected: <int>{_filter},
                    onSelectionChanged: (Set<int> selection) {
                      setState(() => _filter = selection.first);
                    },
                  ),
                ),
                Expanded(
                  child: habits.isEmpty
                      ? _EmptyState(
                          filter: _filter,
                          hasHabits: hasHabits,
                          onAdd: _openAddHabit,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(top: 8, bottom: 96),
                          itemCount: habits.length,
                          itemBuilder: (BuildContext context, int index) {
                            final Habit habit = habits[index];
                            return HabitTile(
                              habit: habit,
                              onToggle: () => _store.toggleHabit(habit.id),
                              onDelete: () => _store.removeHabit(habit.id),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int percent = (store.progress * 100).round();

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 64,
              height: 64,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: store.progress,
                      strokeWidth: 7,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                  Text(
                    '$percent%',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    store.allDone ? 'All done — great job!' : 'Daily checklist',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${store.completed} of ${store.total} habits completed today',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: store.progress,
                      minHeight: 6,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.filter,
    required this.hasHabits,
    required this.onAdd,
  });

  final int filter;
  final bool hasHabits;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final IconData icon;
    final String title;
    final String message;

    if (!hasHabits) {
      icon = Icons.checklist_rtl;
      title = 'No habits yet';
      message = 'Add your first daily habit and start building momentum.';
    } else if (filter == 1) {
      icon = Icons.celebration_outlined;
      title = 'All caught up';
      message = 'Every habit is checked off for today.';
    } else {
      icon = Icons.radio_button_unchecked;
      title = 'Nothing completed yet';
      message = 'Check off a habit and it will show up here.';
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (!hasHabits) ...<Widget>[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Add a habit'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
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
  return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
}
