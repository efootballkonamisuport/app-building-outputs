import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'add_habit_sheet.dart';
import 'habit.dart';
import 'theme.dart';
import 'widgets.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final habits = store.habits;
        final total = habits.length;
        final done = store.completedOn(now);
        final ratio = total == 0 ? 0.0 : done / total;
        final allDone = total > 0 && done == total;

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              title: const Text('Today'),
              actions: [
                IconButton(
                  onPressed: () => showAddHabitSheet(context, store),
                  tooltip: 'Add habit',
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    formatShortDate(now),
                    style: textTheme.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ProgressCard(
                    done: done,
                    total: total,
                    ratio: ratio,
                    allDone: allDone,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Daily checklist',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (total > 0)
                        Text(
                          '$done/$total',
                          style: textTheme.labelLarge?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.checklist_rounded,
                      title: 'No habits yet',
                      message: 'Add your first habit and start a daily streak.',
                      actionLabel: 'Add habit',
                      onAction: () => showAddHabitSheet(context, store),
                    )
                  else
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: HabitTile(
                          habit: habit,
                          date: now,
                          onToggle: () {
                            HapticFeedback.selectionClick();
                            store.toggle(habit, now);
                          },
                        ),
                      ),
                  if (habits.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => showAddHabitSheet(context, store),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add habit'),
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.done,
    required this.total,
    required this.ratio,
    required this.allDone,
  });

  final int done;
  final int total;
  final double ratio;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final success = successColor(context);
    final percent = (ratio * 100).round();

    final String headline;
    if (total == 0) {
      headline = 'No habits yet';
    } else if (allDone) {
      headline = 'All done for today';
    } else {
      headline = '$done of $total complete';
    }

    final String message;
    if (total == 0) {
      message = 'Add a habit to begin your checklist.';
    } else if (allDone) {
      message = 'Every habit is checked off. Nice work.';
    } else if (done == 0) {
      message = 'Check off your first habit to get moving.';
    } else {
      message = '${total - done} left to finish today.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: allDone
            ? Color.alphaBlend(
                success.withValues(
                  alpha: scheme.brightness == Brightness.dark ? 0.18 : 0.1,
                ),
                scheme.surfaceContainerHigh,
              )
            : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: allDone
              ? success.withValues(alpha: 0.4)
              : scheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  headline,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: allDone
                      ? success.withValues(alpha: 0.18)
                      : scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$percent%',
                  style: textTheme.labelLarge?.copyWith(
                    color: allDone ? success : scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : ratio,
              minHeight: 10,
              backgroundColor: scheme.surfaceContainerHighest,
              color: allDone ? success : scheme.primary,
              semanticsLabel: 'Daily progress, $done of $total habits complete',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                allDone ? Icons.celebration_rounded : Icons.flag_rounded,
                size: 18,
                color: allDone ? success : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
