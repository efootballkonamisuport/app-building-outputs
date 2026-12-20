import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/habit_editor.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? _) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = store.habits;
        final int total = habits.length;
        final int done = store.doneToday;

        return Scaffold(
          body: CustomScrollView(
            slivers: <Widget>[
              SliverAppBar.large(
                title: const Text('Today'),
                actions: <Widget>[
                  IconButton(
                    tooltip: 'Add habit',
                    onPressed: () => showHabitEditor(context, store),
                    icon: const Icon(Icons.add),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                sliver: SliverList.list(
                  children: <Widget>[
                    Text(
                      longDate(DateTime.now()),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _ProgressCard(store: store),
                    const SizedBox(height: 24),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Daily checklist',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (done > 0)
                          TextButton.icon(
                            onPressed: () {
                              store.resetToday();
                              HapticFeedback.selectionClick();
                            },
                            icon: const Icon(Icons.restart_alt, size: 18),
                            label: const Text('Reset'),
                          )
                        else if (total > 0)
                          Text(
                            '$done of $total',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (total == 0)
                      _EmptyChecklist(
                        onAdd: () => showHabitEditor(context, store),
                      )
                    else
                      for (final Habit habit in habits) ...<Widget>[
                        _HabitCheckTile(
                          habit: habit,
                          done: store.isDoneToday(habit),
                          streak: store.currentStreak(habit),
                          onToggle: () {
                            store.toggle(habit);
                            HapticFeedback.selectionClick();
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: total == 0
                          ? () => showHabitEditor(context, store)
                          : (store.allDoneToday
                              ? null
                              : () {
                                  store.markAllDone();
                                  HapticFeedback.mediumImpact();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'All habits checked off for today.',
                                      ),
                                    ),
                                  );
                                }),
                      icon: Icon(
                        store.allDoneToday
                            ? Icons.task_alt
                            : Icons.done_all_rounded,
                      ),
                      label: Text(
                        total == 0
                            ? 'Create your first habit'
                            : store.allDoneToday
                                ? 'All done for today'
                                : 'Mark all as done',
                      ),
                    ),
                  ],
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
  const _ProgressCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SuccessColors success = theme.extension<SuccessColors>() ??
        const SuccessColors(
          success: Color(0xFF2F6B3B),
          onSuccess: Colors.white,
          container: Color(0xFFD7F5D8),
        );
    final int total = store.total;
    final int done = store.doneToday;
    final double progress = store.todayProgress;
    final int percent = (progress * 100).round();
    final bool allDone = store.allDoneToday;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: <Widget>[
          Semantics(
            label: 'Daily progress',
            value: '$percent percent',
            child: SizedBox(
              width: 92,
              height: 92,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, double value, Widget? _) {
                  return Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: value,
                          strokeWidth: 9,
                          strokeCap: StrokeCap.round,
                          backgroundColor: scheme.surfaceContainerHighest,
                          color: allDone ? success.success : scheme.primary,
                        ),
                      ),
                      Text(
                        '$percent%',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  total == 0
                      ? 'A fresh start'
                      : allDone
                          ? 'All done. Nice work.'
                          : 'Keep the streak going',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  total == 0
                      ? 'Add a habit to build your daily checklist.'
                      : '$done of $total habits complete today',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (allDone) ...<Widget>[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: success.container,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.emoji_events_outlined,
                          size: 16,
                          color: success.success,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Perfect day',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: success.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChecklist extends StatelessWidget {
  const _EmptyChecklist({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.checklist_rounded,
              size: 32,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Your checklist is clear',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Start with one small habit you can repeat every day.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add a habit'),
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
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = habitPalette[habit.colorIndex % habitPalette.length];

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: done ? 0.28 : 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  habit.emoji,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color:
                            done ? scheme.onSurfaceVariant : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      done
                          ? 'Done today'
                          : streak > 0
                              ? streakLabel(streak)
                              : 'Tap to check off',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: done ? scheme.primary : scheme.onSurfaceVariant,
                        fontWeight: done ? FontWeight.w600 : null,
                      ),
                    ),
                  ],
                ),
              ),
              Semantics(
                label: 'Mark ${habit.name} as ${done ? 'not done' : 'done'}',
                child: ExcludeSemantics(
                  child: Checkbox(
                    value: done,
                    onChanged: (_) => onToggle(),
                    shape: const CircleBorder(),
                    side: BorderSide(color: scheme.outline, width: 1.5),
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
