import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_widgets.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _createHabit(BuildContext context) async {
    final saved = await showHabitEditor(context, store);
    if (!context.mounted || saved == null) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${saved.name} added to your checklist.')),
      );
  }

  void _toggleHabit(Habit habit) {
    final completed = habit.isCompletedOn(store.today);
    if (completed) {
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.lightImpact();
    }
    store.toggleToday(habit.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final children = <Widget>[
      Row(
        children: <Widget>[
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Load 36-1',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      Text(
        fullDateLabel(store.today),
        style: theme.textTheme.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 20),
    ];

    if (store.isEmpty) {
      children.add(
        EmptyState(
          icon: Icons.playlist_add_check_circle_outlined,
          title: 'Start a small routine',
          message:
              'Add a habit you can check off each day. One small action is enough to begin.',
          actionLabel: 'Create your first habit',
          onAction: () => _createHabit(context),
        ),
      );
    } else {
      children.add(_DailyOverview(store: store));
      children.add(
        SectionHeader(
          title: "Today's checklist",
          trailing:
              store.allDoneToday ? 'All done' : '${store.remainingToday} left',
          padding: const EdgeInsets.fromLTRB(4, 24, 4, 4),
        ),
      );

      for (final period in HabitPeriod.values) {
        final periodHabits = store.habitsInPeriod(period);
        if (periodHabits.isEmpty) {
          continue;
        }
        final doneCount = periodHabits
            .where((habit) => habit.isCompletedOn(store.today))
            .length;
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
            child: Row(
              children: <Widget>[
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    period.icon,
                    size: 17,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      period.label,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$doneCount of ${periodHabits.length}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        );
        for (var index = 0; index < periodHabits.length; index++) {
          final habit = periodHabits[index];
          children.add(
            Padding(
              padding: EdgeInsets.only(
                bottom: index == periodHabits.length - 1 ? 0 : 10,
              ),
              child: _TodayHabitTile(
                habit: habit,
                completed: habit.isCompletedOn(store.today),
                streak: store.currentStreak(habit),
                onToggle: () => _toggleHabit(habit),
              ),
            ),
          );
        }
      }

      children.add(const SizedBox(height: 20));
      children.add(
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _createHabit(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New habit'),
          ),
        ),
      );
      children.add(const SizedBox(height: 10));
      children.add(
        Text(
          'Tap a habit to check it off. Your progress updates right away.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.35,
          ),
        ),
      );
    }

    return CustomScrollView(
      primary: false,
      slivers: <Widget>[
        const SliverAppBar.large(
          title: Text('Today'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverList.list(children: children),
        ),
      ],
    );
  }
}

class _DailyOverview extends StatelessWidget {
  const _DailyOverview({required this.store});

  final HabitStore store;

  String _message() {
    final done = store.completedToday;
    final total = store.totalCount;
    if (done == 0) {
      return 'A fresh start. Pick one habit to begin.';
    }
    if (done >= total) {
      return 'All done for today. Enjoy the win.';
    }
    final left = total - done;
    if (left == 1) {
      return 'One habit left in your checklist.';
    }
    return '$left habits left in your checklist.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = scheme.onPrimaryContainer;
    final progress = store.todayProgress;
    final done = store.completedToday;
    final total = store.totalCount;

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
                      'Daily progress',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$done of $total',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w800,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      total == 1
                          ? 'habit complete today'
                          : 'habits complete today',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ExcludeSemantics(
                child: ProgressRing(
                  value: progress,
                  label: '${store.todayPercent}%',
                  color: foreground,
                  trackColor: foreground.withValues(alpha: 0.16),
                  textColor: foreground,
                  size: 86,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              color: foreground,
              backgroundColor: foreground.withValues(alpha: 0.16),
              semanticsLabel: 'Daily progress: $done of $total habits complete',
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _message(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayHabitTile extends StatelessWidget {
  const _TodayHabitTile({
    required this.habit,
    required this.completed,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final background =
        completed ? scheme.secondaryContainer : scheme.surfaceContainerLow;
    final foreground =
        completed ? scheme.onSecondaryContainer : scheme.onSurface;
    final supporting =
        completed ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;
    final streakLabel = streak == 0
        ? 'No streak yet'
        : streak == 1
            ? '1 day streak'
            : '$streak day streak';

    return Semantics(
      button: true,
      checked: completed,
      label: '${habit.name}, $streakLabel',
      hint: completed
          ? 'Double tap to mark as not done'
          : 'Double tap to mark as done',
      onTap: onToggle,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: completed
                ? Colors.transparent
                : scheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              child: Row(
                children: <Widget>[
                  HabitGlyph(habit: habit, size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          habit.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: foreground,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                            decoration: completed
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            decorationColor: foreground.withValues(alpha: 0.65),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: 17,
                              color: completed
                                  ? scheme.onSecondaryContainer
                                  : (streak > 0
                                      ? scheme.tertiary
                                      : scheme.onSurfaceVariant),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                streakLabel,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: supporting,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  CheckCircle(completed: completed),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
