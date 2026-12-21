import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/habit_editor.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final DateTime today = dayOnly(DateTime.now());
    final int total = store.habits.length;
    final int doneCount = store.completionsOn(today);
    final bool allDone = total > 0 && doneCount == total;

    if (total == 0) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          Text(
            formatLongDate(today),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 16),
          _EmptyToday(onAdd: () => openHabitEditor(context)),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: <Widget>[
        _TodayHeader(
          date: today,
          doneCount: doneCount,
          total: total,
          allDone: allDone,
        ),
        const SizedBox(height: 20),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Daily checklist',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            const SizedBox(width: 8),
            Semantics(
              label: '$doneCount of $total habits done',
              child: ExcludeSemantics(
                child: Text(
                  '$doneCount/$total',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final Habit habit in store.habits)
          TodayHabitTile(
            habit: habit,
            done: store.isDone(habit, today),
            streak: store.currentStreak(habit),
            onToggle: () {
              final bool wasDone = store.isDone(habit, today);
              if (wasDone) {
                HapticFeedback.selectionClick();
              } else {
                HapticFeedback.lightImpact();
              }
              store.toggle(habit, today);
            },
          ),
        const SizedBox(height: 8),
        if (!allDone)
          FilledButton.icon(
            onPressed: () {
              HapticFeedback.mediumImpact();
              store.setAll(today, true);
            },
            icon: const Icon(Icons.done_all),
            label: const Text('Mark all as done'),
          )
        else
          OutlinedButton.icon(
            onPressed: () {
              HapticFeedback.selectionClick();
              store.setAll(today, false);
            },
            icon: const Icon(Icons.undo),
            label: const Text('Clear today\'s checks'),
          ),
      ],
    );
  }
}

class _TodayHeader extends StatelessWidget {
  const _TodayHeader({
    required this.date,
    required this.doneCount,
    required this.total,
    required this.allDone,
  });

  final DateTime date;
  final int doneCount;
  final int total;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final double rate = total == 0 ? 0 : doneCount / total;
    final int percent = (rate * 100).round();

    final Color onCard = scheme.onPrimaryContainer;
    final Color track = onCard.withValues(alpha: 0.16);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    formatLongDate(date),
                    style: text.labelLarge?.copyWith(color: onCard),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    allDone ? 'All done for today' : '$doneCount of $total complete',
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: onCard,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    allDone
                        ? 'Nice work. Your routine is taking care of you.'
                        : 'A little progress still counts. Keep going.',
                    style: text.bodyMedium?.copyWith(color: onCard),
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: rate.clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: track,
                      color: onCard,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Semantics(
              label: '$percent percent of today\'s habits complete',
              child: SizedBox(
                width: 76,
                height: 76,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    CircularProgressIndicator(
                      value: rate.clamp(0.0, 1.0),
                      strokeWidth: 8,
                      backgroundColor: track,
                      color: onCard,
                    ),
                    Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: ExcludeSemantics(
                            child: Text(
                              '$percent%',
                              style: text.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: onCard,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyToday extends StatelessWidget {
  const _EmptyToday({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: <Widget>[
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.checklist_rounded,
                size: 32,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Your day is clear',
              textAlign: TextAlign.center,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Add a habit to start a simple daily checklist.',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () {
                HapticFeedback.selectionClick();
                onAdd();
              },
              icon: const Icon(Icons.add),
              label: const Text('Add a habit'),
            ),
          ],
        ),
      ),
    );
  }
}
