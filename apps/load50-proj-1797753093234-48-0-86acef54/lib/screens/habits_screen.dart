import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_tracker_controller.dart';
import '../widgets/common.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.controller,
    required this.onAddHabit,
    required this.onEditHabit,
  });

  final HabitTrackerController controller;
  final VoidCallback onAddHabit;
  final ValueChanged<Habit> onEditHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = controller.habits;

        if (habits.isEmpty) {
          return CustomScrollView(
            primary: false,
            slivers: [
              const SliverAppBar.large(title: Text('Habits')),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ScreenEmptyState(
                      icon: Icons.playlist_add_check_circle_rounded,
                      title: 'Start your routine',
                      message:
                          'Create a habit, choose its days, and it will appear on your daily checklist.',
                      actionLabel: 'Create a habit',
                      onAction: onAddHabit,
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        return CustomScrollView(
          primary: false,
          slivers: [
            const SliverAppBar.large(title: Text('Habits')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    'Choose what shows up on your daily checklist.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'All habits',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CountPill(
                        icon: Icons.repeat_rounded,
                        label: '${habits.length} active',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final habit in habits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _HabitManageCard(
                        habit: habit,
                        today: controller.today,
                        onEdit: () => onEditHabit(habit),
                      ),
                    ),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
    required this.habit,
    required this.today,
    required this.onEdit,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streak = habit.currentStreak(today);
    final streakLabel = streak > 0 ? '$streak-day streak' : 'No streak yet';
    final checkIns = habit.totalCompletions;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Row(
              children: [
                HabitBadge(
                  emoji: habit.emoji,
                  accentIndex: habit.accentIndex,
                  size: 48,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        habit.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        habit.scheduleLabel,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$streakLabel, $checkIns check-in${checkIns == 1 ? '' : 's'}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.edit_outlined,
                  size: 22,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
