import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/tracker_scope.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final model = TrackerScope.of(context);
    final habits = model.habits;

    return CustomScrollView(
      slivers: [
        const SliverAppBar.large(pinned: true, title: Text('Your habits')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                'Shape a daily checklist that feels light. Tap a habit to change its name, icon, or time.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              if (habits.isEmpty)
                const EmptyState(
                  icon: Icons.spa_rounded,
                  title: 'No habits yet',
                  message: 'Start with one tiny reset. You can add more whenever it feels right.',
                )
              else
                for (var index = 0; index < habits.length; index++) ...[
                  if (index > 0) const SizedBox(height: 10),
                  HabitTile(
                    habit: habits[index],
                    completed: model.isCompletedToday(habits[index].id),
                    streak: model.streakFor(habits[index]),
                    onTap: () => openHabitEditor(context, habit: habits[index]),
                    onEdit: () =>
                        openHabitEditor(context, habit: habits[index]),
                    onDelete: () => _confirmDelete(context, habits[index]),
                  ),
                ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => openHabitEditor(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New habit'),
                ),
              ),
              if (habits.isNotEmpty) ...[
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    '${habits.length} ${habits.length == 1 ? 'habit' : 'habits'} in your daily reset',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final model = TrackerScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: const Text('Delete this habit?'),
          content: Text(
            '“${habit.title}” and its check-ins will be removed from this session. This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      model.deleteHabit(habit.id);
      HapticFeedback.mediumImpact();
    }
  }
}
