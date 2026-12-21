import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_widgets.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
  });

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return CustomScrollView(
      key: const PageStorageKey<String>('habits-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Habits')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              if (store.isEmpty)
                EmptyStateCard(
                  icon: Icons.checklist_rounded,
                  title: 'No habits yet',
                  message:
                      'Think of one small action that would make your day feel better.',
                  actionLabel: 'New habit',
                  onAction: () => showHabitEditor(context, store),
                )
              else ...<Widget>[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: <Widget>[
                    Text(
                      '${store.totalHabits} daily ${store.totalHabits == 1 ? 'habit' : 'habits'}',
                      style: textTheme.titleMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => showHabitEditor(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...store.habits.map(
                  (Habit habit) => Padding(
                    key: ValueKey<String>('habit-row-${habit.id}'),
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _HabitListCard(habit: habit, store: store),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Every habit appears on your daily checklist. Tap a habit to edit it.',
                  style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _HabitListCard extends StatelessWidget {
  const _HabitListCard({
    required this.habit,
    required this.store,
  });

  final Habit habit;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final streak = store.currentStreak(habit);
    final weekCount = store.weeklyCount(habit);
    final streakLabel = streak > 0 ? '$streak day${streak == 1 ? '' : 's'} streak' : 'Every day';

    return Material(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: InkWell(
        onTap: () => showHabitEditor(context, store, habit: habit),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              HabitEmojiTile(habit: habit, size: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: textTheme.titleMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$streakLabel · $weekCount of 7 this week',
                      style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ExcludeSemantics(
                child: Icon(
                  Icons.edit_outlined,
                  size: 22,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
