import 'package:flutter/material.dart';

import '../habit_editor_sheet.dart';
import '../habit_tracker_state.dart';
import '../models.dart';
import '../widgets/common.dart';

class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key, required this.state});

  final HabitTrackerState state;

  @override
  Widget build(BuildContext context) {
    final habits = state.habits;
    return LayoutBuilder(
      builder: (context, constraints) {
        final inset = horizontalInset(constraints.maxWidth);
        return CustomScrollView(
          key: const PageStorageKey<String>('habits-scroll'),
          slivers: [
            const SliverAppBar.large(
              pinned: true,
              title: Text('Habits'),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(inset, 0, inset, 32),
              sliver: SliverList.list(
                children: [
                  if (habits.isEmpty)
                    EmptyStateCard(
                      icon: Icons.fact_check_rounded,
                      title: 'Your routines live here',
                      message:
                          'Add a habit you want to practice, choose its days, and it will appear on your daily checklist.',
                      actionLabel: 'Create your first habit',
                      onAction: () => showHabitEditor(context, state),
                    )
                  else ...[
                    SectionHeader(
                      title: 'Your routines',
                      trailing: StatusPill(
                        icon: Icons.format_list_bulleted_rounded,
                        label: pluralize(habits.length, 'habit'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (var index = 0; index < habits.length; index++) ...[
                      _HabitListTile(
                        habit: habits[index],
                        streak: state.currentStreak(habits[index]),
                        onEdit: () => showHabitEditor(
                          context,
                          state,
                          habit: habits[index],
                        ),
                      ),
                      if (index < habits.length - 1) const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => showHabitEditor(context, state),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('New habit'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HabitListTile extends StatelessWidget {
  const _HabitListTile({
    required this.habit,
    required this.streak,
    required this.onEdit,
  });

  final Habit habit;
  final int streak;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streakLabel = streak > 0
        ? '${pluralize(streak, 'day')} streak'
        : 'No streak yet';

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
            child: Row(
              children: [
                HabitGlyph(habit: habit, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          InfoChip(
                            icon: Icons.repeat_rounded,
                            label: habit.schedule.label,
                          ),
                          InfoChip(
                            icon: Icons.local_fire_department_rounded,
                            label: streakLabel,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Edit ${habit.name}',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
