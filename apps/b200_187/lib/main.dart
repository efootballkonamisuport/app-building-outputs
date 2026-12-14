import 'package:flutter/material.dart';

void main() {
  runApp(const HabitTrackerApp());
}

class HabitTrackerApp extends StatelessWidget {
  const HabitTrackerApp({super.key});

  static const Color _seed = Color(0xFF3F7E5C);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Habit Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const HabitHomePage(),
    );
  }
}

DateTime dayOf(DateTime value) => DateTime(value.year, value.month, value.day);

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    Set<DateTime>? completedDates,
  }) : completedDates = completedDates ?? <DateTime>{};

  final String id;
  String name;
  IconData icon;
  Color color;
  final Set<DateTime> completedDates;

  bool isDoneOn(DateTime day) => completedDates.contains(dayOf(day));

  void toggle(DateTime day) {
    final target = dayOf(day);
    if (!completedDates.add(target)) {
      completedDates.remove(target);
    }
  }

  int streak(DateTime today) {
    var cursor = dayOf(today);
    if (!completedDates.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (completedDates.contains(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int completionsInLastWeek(DateTime today) {
    final start = dayOf(today);
    var total = 0;
    for (var i = 0; i < 7; i++) {
      if (completedDates.contains(start.subtract(Duration(days: i)))) {
        total++;
      }
    }
    return total;
  }
}

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get total => _habits.length;

  int doneCount(DateTime day) =>
      _habits.where((habit) => habit.isDoneOn(day)).length;

  double progress(DateTime day) =>
      _habits.isEmpty ? 0 : doneCount(day) / _habits.length;

  void toggle(Habit habit, DateTime day) {
    habit.toggle(day);
    notifyListeners();
  }

  void add({required String name, required IconData icon, required Color color}) {
    _habits.add(
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        icon: icon,
        color: color,
      ),
    );
    notifyListeners();
  }

  void remove(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void restore(int index, Habit habit) {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seed() {
    final today = dayOf(DateTime.now());
    DateTime ago(int days) => today.subtract(Duration(days: days));

    _habits.addAll([
      Habit(
        id: 'water',
        name: 'Drink 8 glasses of water',
        icon: Icons.water_drop_outlined,
        color: const Color(0xFF2E86DE),
        completedDates: {today, ago(1), ago(2), ago(3), ago(4), ago(6)},
      ),
      Habit(
        id: 'read',
        name: 'Read 20 pages',
        icon: Icons.menu_book_outlined,
        color: const Color(0xFFE67E22),
        completedDates: {ago(1), ago(2), ago(5)},
      ),
      Habit(
        id: 'move',
        name: 'Exercise 30 minutes',
        icon: Icons.directions_run,
        color: const Color(0xFFE74C3C),
        completedDates: {ago(1), ago(3), ago(4)},
      ),
      Habit(
        id: 'meditate',
        name: 'Meditate for 10 minutes',
        icon: Icons.self_improvement,
        color: const Color(0xFF8E44AD),
        completedDates: {today, ago(1), ago(2)},
      ),
      Habit(
        id: 'sleep',
        name: 'Lights out by 11 PM',
        icon: Icons.bedtime_outlined,
        color: const Color(0xFF16A085),
        completedDates: {ago(2), ago(3)},
      ),
    ]);
  }
}

const List<String> _weekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

const List<String> _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _monthNames = [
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

String formatFullDate(DateTime date) =>
    '${_weekdayNames[date.weekday - 1]}, ${_monthNames[date.month - 1]} ${date.day}';

class HabitHomePage extends StatefulWidget {
  const HabitHomePage({super.key});

  @override
  State<HabitHomePage> createState() => _HabitHomePageState();
}

class _HabitHomePageState extends State<HabitHomePage> {
  final HabitStore _store = HabitStore();
  final DateTime _today = dayOf(DateTime.now());

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  void _deleteHabit(Habit habit) {
    final index = _store.habits.indexWhere((item) => item.id == habit.id);
    _store.remove(habit.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${habit.name}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _store.restore(index, habit),
          ),
        ),
      );
  }

  Future<void> _showAddHabit() async {
    final nameController = TextEditingController();
    var selectedIcon = Icons.self_improvement;
    var selectedColor = const Color(0xFF3F7E5C);

    const iconChoices = <IconData>[
      Icons.self_improvement,
      Icons.water_drop_outlined,
      Icons.directions_run,
      Icons.menu_book_outlined,
      Icons.bedtime_outlined,
      Icons.fitness_center,
      Icons.local_drink_outlined,
      Icons.brush_outlined,
      Icons.music_note_outlined,
      Icons.spa_outlined,
      Icons.coffee_outlined,
      Icons.alarm,
    ];

    const colorChoices = <Color>[
      Color(0xFF3F7E5C),
      Color(0xFF2E86DE),
      Color(0xFFE74C3C),
      Color(0xFFE67E22),
      Color(0xFF8E44AD),
      Color(0xFF16A085),
      Color(0xFFD81B60),
      Color(0xFF546E7A),
    ];

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final scheme = Theme.of(context).colorScheme;
            final canSubmit = nameController.text.trim().isNotEmpty;

            return AlertDialog(
              title: const Text('New habit'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      autofocus: true,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) => setDialogState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Habit name',
                        hintText: 'e.g. Stretch for 5 minutes',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Icon', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final icon in iconChoices)
                          InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () =>
                                setDialogState(() => selectedIcon = icon),
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: selectedIcon == icon
                                  ? scheme.primary
                                  : scheme.surfaceContainerHighest,
                              child: Icon(
                                icon,
                                size: 20,
                                color: selectedIcon == icon
                                    ? scheme.onPrimary
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('Color', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final color in colorChoices)
                          InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () =>
                                setDialogState(() => selectedColor = color),
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: color,
                                border: Border.all(
                                  color: selectedColor == color
                                      ? scheme.onSurface
                                      : Colors.transparent,
                                  width: 3,
                                ),
                              ),
                              child: selectedColor == color
                                  ? const Icon(Icons.check,
                                      size: 18, color: Colors.white)
                                  : null,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: canSubmit
                      ? () {
                          _store.add(
                            name: nameController.text.trim(),
                            icon: selectedIcon,
                            color: selectedColor,
                          );
                          Navigator.of(dialogContext).pop();
                        }
                      : null,
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final done = _store.doneCount(_today);
        final total = _store.total;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Habit Tracker'),
            centerTitle: false,
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showAddHabit,
            icon: const Icon(Icons.add),
            label: const Text('New habit'),
          ),
          body: total == 0
              ? _EmptyState(onAdd: _showAddHabit)
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: _ProgressCard(
                        date: _today,
                        done: done,
                        total: total,
                        progress: _store.progress(_today),
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: total,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final habit = _store.habits[index];
                          return _HabitCard(
                            habit: habit,
                            today: _today,
                            onToggleToday: () => _store.toggle(habit, _today),
                            onToggleDay: (day) => _store.toggle(habit, day),
                            onDelete: () => _deleteHabit(habit),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.date,
    required this.done,
    required this.total,
    required this.progress,
  });

  final DateTime date;
  final int done;
  final int total;
  final double progress;

  String get _message {
    if (progress >= 1) {
      return 'All done — great work today!';
    }
    if (progress >= 0.5) {
      return 'More than halfway there. Keep going!';
    }
    if (progress > 0) {
      return 'A good start. One habit at a time.';
    }
    return "Let's check off your first habit.";
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: EdgeInsets.zero,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 68,
              height: 68,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 68,
                    height: 68,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 7,
                      backgroundColor:
                          scheme.onPrimaryContainer.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(
                          scheme.onPrimaryContainer),
                    ),
                  ),
                  Text(
                    '${(progress * 100).round()}%',
                    style: textTheme.titleMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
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
                children: [
                  Text(
                    formatFullDate(date),
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$done of $total completed',
                    style: textTheme.titleLarge?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _message,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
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

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.today,
    required this.onToggleToday,
    required this.onToggleDay,
    required this.onDelete,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onToggleToday;
  final ValueChanged<DateTime> onToggleDay;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final done = habit.isDoneOn(today);
    final streak = habit.streak(today);
    final weekCount = habit.completionsInLastWeek(today);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: onToggleToday,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 6, 8),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: done
                          ? habit.color
                          : habit.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      done ? Icons.check : habit.icon,
                      color: done ? Colors.white : habit.color,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.name,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            decoration: done
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            color: done
                                ? scheme.onSurface.withValues(alpha: 0.6)
                                : scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          streak > 0
                              ? '🔥 $streak-day streak · $weekCount/7 this week'
                              : 'No streak yet · $weekCount/7 this week',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete habit',
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
            child: Row(
              children: [
                for (var offset = 6; offset >= 0; offset--)
                  _DayDot(
                    date: today.subtract(Duration(days: offset)),
                    done: habit.isDoneOn(
                        today.subtract(Duration(days: offset))),
                    today: today,
                    color: habit.color,
                    onTap: () =>
                        onToggleDay(today.subtract(Duration(days: offset))),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.date,
    required this.done,
    required this.today,
    required this.color,
    required this.onTap,
  });

  final DateTime date;
  final bool done;
  final DateTime today;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isToday = sameDay(date, today);

    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _weekdayLetters[date.weekday - 1],
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                ),
          ),
          const SizedBox(height: 4),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? color : Colors.transparent,
                border: Border.all(
                  color: done ? color : scheme.outlineVariant,
                  width: isToday ? 2 : 1,
                ),
              ),
              child: done
                  ? const Icon(Icons.check, size: 18, color: Colors.white)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.checklist_rtl, size: 72, color: scheme.primary),
            const SizedBox(height: 16),
            Text(
              'No habits yet',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first habit and start building a daily routine.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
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
