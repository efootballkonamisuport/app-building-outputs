import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onOpenHabits,
  });

  final HabitStore store;
  final VoidCallback onOpenHabits;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final today = startOfDay(DateTime.now());
        final habits = store.habits;
        final done = store.completedCount(today);
        final total = habits.length;
        final allDone = total > 0 && done == total;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: <Widget>[
            _DatePill(date: today),
            const SizedBox(height: 16),
            Text(
              allDone ? 'You did it today.' : 'Make today count.',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              allDone
                  ? 'Every habit is checked off. Enjoy the calm.'
                  : 'One small check at a time.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 20),
            if (total == 0)
              _EmptyChecklist(onCreate: () => _openEditor(context))
            else ...<Widget>[
              _ProgressCard(
                done: done,
                total: total,
                onMarkAll: allDone
                    ? null
                    : () {
                        HapticFeedback.mediumImpact();
                        store.markAllDone(today);
                      },
              ),
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Daily checklist',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$done of $total',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...habits.map(
                (habit) => HabitTile(
                  key: ValueKey<String>(habit.id),
                  habit: habit,
                  completed: habit.isDone(today),
                  streak: habit.streak(today),
                  onToggle: () {
                    HapticFeedback.lightImpact();
                    store.toggle(habit, today);
                  },
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => _openEditor(context),
                icon: const Icon(Icons.add_rounded),
                label: Text(
                  allDone ? 'Add another habit' : 'Add a habit',
                ),
              ),
              if (total > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextButton(
                    onPressed: onOpenHabits,
                    child: const Text('Manage habits'),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _openEditor(BuildContext context) {
    return showHabitEditor(context, store);
  }
}

class _DatePill extends StatelessWidget {
  const _DatePill({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.calendar_today_rounded,
              size: 16,
              color: scheme.primary,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                compactDate(date),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.done,
    required this.total,
    required this.onMarkAll,
  });

  final int done;
  final int total;
  final VoidCallback? onMarkAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = theme.extension<AppSemantics>();
    final success = semantics?.success ?? scheme.primary;
    final successContainer = semantics?.successContainer ?? scheme.primaryContainer;
    final onSuccessContainer =
        semantics?.onSuccessContainer ?? scheme.onPrimaryContainer;
    final ratio = total == 0 ? 0.0 : done / total;
    final complete = done == total;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: complete ? successContainer : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SizedBox(
                width: 76,
                height: 76,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: ratio),
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: value,
                            strokeWidth: 8,
                            strokeCap: StrokeCap.round,
                            color: complete ? success : scheme.primary,
                            backgroundColor: complete
                                ? onSuccessContainer.withValues(alpha: 0.2)
                                : scheme.surfaceContainerHighest,
                          ),
                        ),
                        Text(
                          '$done/$total',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: complete ? onSuccessContainer : null,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      complete ? 'All done for today' : '${total - done} to go',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: complete ? onSuccessContainer : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      complete
                          ? 'Your streak is safe. Come back tomorrow.'
                          : 'You have checked off $done of $total habits.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: complete
                            ? onSuccessContainer.withValues(alpha: 0.85)
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (onMarkAll != null) ...<Widget>[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onMarkAll,
                icon: const Icon(Icons.done_all_rounded, size: 18),
                label: const Text('Mark all done'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyChecklist extends StatelessWidget {
  const _EmptyChecklist({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.eco_rounded,
              size: 36,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'A fresh start',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Add your first habit and build a calmer daily routine.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create your first habit'),
          ),
        ],
      ),
    );
  }
}
