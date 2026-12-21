import 'package:flutter/material.dart';

import '../app_settings.dart';
import '../habit_store.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.settings,
    required this.onAddHabit,
  });

  final HabitStore store;
  final AppSettings settings;
  final VoidCallback onAddHabit;

  void _toggleHabit(BuildContext context, Habit habit) {
    final nowDone = store.toggleToday(habit);
    if (nowDone) {
      settings.successFeedback();
    } else {
      settings.tapFeedback();
    }
    if (nowDone && store.allDoneToday) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('All habits done for today. Nicely done.'),
            duration: Duration(seconds: 2),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final habits = store.habits;
        final total = habits.length;
        final done = store.doneTodayCount;

        return CustomScrollView(
          slivers: [
            SliverAppBar.large(
              title: const Text('Today'),
              pinned: true,
              actions: [
                IconButton(
                  tooltip: 'Add habit',
                  onPressed: onAddHabit,
                  icon: const Icon(Icons.add_rounded),
                ),
                const SizedBox(width: 4),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              sliver: SliverList.list(
                children: [
                  Text(
                    formatFullDate(now),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (total == 0) ...[
                    EmptyState(
                      emoji: '🌱',
                      title: 'A calm place to begin',
                      message:
                          'Add one habit you can repeat each day. It will show up here as a simple checklist.',
                      actionLabel: 'Add your first habit',
                      onAction: onAddHabit,
                    ),
                  ] else ...[
                    _TodaySummaryCard(store: store, settings: settings),
                    const SizedBox(height: 24),
                    SectionHeader(
                      title: 'Daily checklist',
                      trailing: Text(
                        '$done of $total done',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: HabitTile(
                          habit: habit,
                          done: habit.isDoneOn(now),
                          onToggle: () => _toggleHabit(context, habit),
                          onDelete: () {
                            store.deleteHabit(habit.id);
                            settings.tapFeedback();
                          },
                        ),
                      ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onAddHabit,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add habit'),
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

class _TodaySummaryCard extends StatelessWidget {
  const _TodaySummaryCard({required this.store, required this.settings});

  final HabitStore store;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = context.semanticColors;
    final total = store.totalCount;
    final done = store.doneTodayCount;
    final allDone = store.allDoneToday;

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProgressRing(
                value: store.todayProgress,
                size: 86,
                strokeWidth: 9,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      allDone ? 'Day complete' : "Today's progress",
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$done of $total habits checked off',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      allDone
                          ? 'Every habit is done. Enjoy the rest of your day.'
                          : '${total - done} to go. One check at a time.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (allDone)
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: semantics.successContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: semantics.onSuccessContainer,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'All done today',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: semantics.onSuccessContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    store.resetToday();
                    settings.tapFeedback();
                  },
                  icon: const Icon(Icons.restart_alt_rounded, size: 18),
                  label: const Text('Reset today'),
                ),
              ],
            )
          else
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  store.markAllDone();
                  settings.successFeedback();
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('All habits checked off. Nicely done.'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                },
                icon: const Icon(Icons.done_all_rounded, size: 18),
                label: const Text('Mark all done'),
              ),
            ),
        ],
      ),
    );
  }
}
