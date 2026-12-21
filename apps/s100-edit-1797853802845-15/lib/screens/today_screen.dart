import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/tracker_scope.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final model = TrackerScope.of(context);
    final habits = model.habits;
    final today = DateTime.now();
    final dateLabel = MaterialLocalizations.of(context).formatFullDate(today);

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          pinned: true,
          title: const Text('Stress 15'),
          actions: [
            IconButton(
              tooltip: 'Add habit',
              onPressed: () => openHabitEditor(context),
              icon: const Icon(Icons.add_rounded),
            ),
            const SizedBox(width: 4),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                dateLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'A calmer day,\none check at a time.',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 20),
              _TodaySummaryCard(
                done: model.completedToday,
                total: habits.length,
                progress: model.todayProgress,
                streak: model.dayStreak,
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      "Today's checklist",
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (habits.isNotEmpty)
                    Text(
                      '${model.completedToday} / ${habits.length}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (habits.isEmpty)
                const EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'A calm, clear day',
                  message: 'Add your first small habit and it will appear here as a daily check.',
                )
              else
                for (var index = 0; index < habits.length; index++) ...[
                  if (index > 0) const SizedBox(height: 10),
                  HabitTile(
                    habit: habits[index],
                    completed: model.isCompletedToday(habits[index].id),
                    streak: model.streakFor(habits[index]),
                    onTap: () => _toggleHabit(context, habits[index]),
                    onToggle: () => _toggleHabit(context, habits[index]),
                  ),
                ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => openHabitEditor(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add a habit'),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  void _toggleHabit(BuildContext context, Habit habit) {
    TrackerScope.of(context).toggleHabit(habit.id);
    HapticFeedback.selectionClick();
  }
}

class _TodaySummaryCard extends StatelessWidget {
  const _TodaySummaryCard({
    required this.done,
    required this.total,
    required this.progress,
    required this.streak,
  });

  final int done;
  final int total;
  final double progress;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final allDone = total > 0 && done == total;
    final hasHabits = total > 0;
    final onContainer = scheme.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DAILY RESET',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: onContainer.withValues(alpha: 0.82),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  hasHabits ? '$done of $total complete' : 'A fresh start',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: onContainer,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    color: scheme.primary,
                    backgroundColor: onContainer.withValues(alpha: 0.14),
                    semanticsLabel: hasHabits
                        ? 'Daily checklist progress: $done of $total habits complete'
                        : 'Daily checklist progress: no habits yet',
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  !hasHabits
                      ? 'Add one small reset for today.'
                      : allDone
                      ? 'Everything is checked off. Enjoy the calm.'
                      : 'Each check is a small pause for yourself.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: onContainer.withValues(alpha: 0.9),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: onContainer.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 18,
                        color: onContainer,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          !hasHabits
                              ? 'Ready when you are'
                              : '$streak day streak',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: onContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(
              allDone ? Icons.done_all_rounded : Icons.checklist_rounded,
              color: scheme.onPrimary,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }
}
