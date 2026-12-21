import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_editor_sheet.dart';
import '../habit_tracker_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key, required this.state});

  final HabitTrackerState state;

  void _toggle(BuildContext context, Habit habit) {
    final today = state.today;
    final wasDone = state.isCompleted(habit.id, today);
    HapticFeedback.selectionClick();
    state.toggleCompletion(habit.id);
    final isDone = state.isCompleted(habit.id, today);
    if (isDone && !wasDone) {
      final total = state.scheduledCount(today);
      final done = state.completedCount(today);
      if (total > 0 && done == total) {
        HapticFeedback.mediumImpact();
        final messenger = ScaffoldMessenger.of(context);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          const SnackBar(content: Text('All done for today. Enjoy the win.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = state.today;
    final scheduled = state.habitsFor(today);
    final total = scheduled.length;
    final done = state.completedCount(today);

    return LayoutBuilder(
      builder: (context, constraints) {
        final inset = horizontalInset(constraints.maxWidth);
        return CustomScrollView(
          key: const PageStorageKey<String>('today-scroll'),
          slivers: [
            const SliverAppBar.large(
              pinned: true,
              title: Text('Stress 57'),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(inset, 0, inset, 32),
              sliver: SliverList.list(
                children: [
                  _DateLine(date: today),
                  const SizedBox(height: 16),
                  if (state.isEmpty)
                    EmptyStateCard(
                      highlighted: true,
                      icon: Icons.eco_rounded,
                      title: 'A calmer day starts small',
                      message:
                          'Choose one tiny habit you can repeat each day. It will show up here as a simple checklist.',
                      actionLabel: 'Create your first habit',
                      onAction: () => showHabitEditor(context, state),
                    )
                  else ...[
                    _TodayProgressCard(done: done, total: total),
                    const SizedBox(height: 24),
                    if (total == 0) ...[
                      const _CalmNotice(),
                      const SizedBox(height: 20),
                      _AddHabitButton(
                        label: 'Add a habit',
                        onPressed: () => showHabitEditor(context, state),
                      ),
                    ] else ...[
                      SectionHeader(
                        title: 'Daily checklist',
                        trailing: _ChecklistPill(done: done, total: total),
                      ),
                      const SizedBox(height: 12),
                      for (var index = 0; index < scheduled.length; index++) ...[
                        TodayHabitTile(
                          habit: scheduled[index],
                          completed: state.isCompleted(
                            scheduled[index].id,
                            today,
                          ),
                          streak: state.currentStreak(scheduled[index]),
                          onToggle: () => _toggle(context, scheduled[index]),
                        ),
                        if (index < scheduled.length - 1)
                          const SizedBox(height: 12),
                      ],
                      const SizedBox(height: 24),
                      _AddHabitButton(
                        label: 'Add another habit',
                        onPressed: () => showHabitEditor(context, state),
                      ),
                    ],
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

class _DateLine extends StatelessWidget {
  const _DateLine({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            Icons.calendar_today_rounded,
            size: 18,
            color: scheme.primary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            formatFullDate(date),
            style: theme.textTheme.titleSmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _ChecklistPill extends StatelessWidget {
  const _ChecklistPill({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final semantic = AppSemanticColors.of(context);
    final allDone = done == total;
    return StatusPill(
      label: allDone ? 'All done' : '${total - done} left',
      icon: allDone
          ? Icons.check_circle_rounded
          : Icons.radio_button_unchecked_rounded,
      backgroundColor: allDone ? semantic.successContainer : null,
      foregroundColor: allDone ? semantic.onSuccessContainer : null,
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ratio = total == 0 ? 0.0 : done / total;
    final percent = (ratio * 100).round();
    final headline = total == 0
        ? 'A lighter day'
        : done == total
        ? 'All done'
        : '$done of $total done';
    final String message;
    if (total == 0) {
      message =
          'Nothing is scheduled for today. Add a habit or simply enjoy the pause.';
    } else if (done == total) {
      message = 'Everything is checked off. Enjoy the rest of your day.';
    } else if (done == 0) {
      message = 'A fresh start. Pick one small step.';
    } else if (done * 2 >= total) {
      message = 'You are building momentum. Keep it gentle.';
    } else {
      message = 'Nice pace. One check at a time.';
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -36,
            bottom: -48,
            child: IgnorePointer(
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: scheme.onPrimaryContainer.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Today's rhythm",
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: Text(
                          headline,
                          key: ValueKey<String>(headline),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        message,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                _ProgressRing(value: ratio, percent: percent),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.value, required this.percent});

  final double value;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return SizedBox(
          width: 92,
          height: 92,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: animatedValue,
                  strokeWidth: 8,
                  strokeCap: StrokeCap.round,
                  backgroundColor: scheme.onPrimaryContainer.withValues(
                    alpha: 0.14,
                  ),
                  color: scheme.primary,
                  semanticsLabel: 'Today progress',
                  semanticsValue: '$percent%',
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Center(
                  child: ExcludeSemantics(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$percent%',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CalmNotice extends StatelessWidget {
  const _CalmNotice();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.spa_rounded,
              color: scheme.onSecondaryContainer,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Nothing on today's list",
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Your habits are taking a pause today. They will return on their scheduled days.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TodayHabitTile extends StatelessWidget {
  const TodayHabitTile({
    super.key,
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
    final streakLabel = streak > 0
        ? '${pluralize(streak, 'day')} in a row'
        : 'Start a streak today';
    final background = completed
        ? Color.alphaBlend(
            scheme.primary.withValues(
              alpha: theme.brightness == Brightness.light ? 0.08 : 0.14,
            ),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;
    final borderColor = completed
        ? scheme.primary.withValues(alpha: 0.38)
        : scheme.outlineVariant.withValues(alpha: 0.65);
    final stateLabel = completed ? 'Done for today' : 'Not done yet';

    return Semantics(
      container: true,
      checked: completed,
      label: '${habit.name}. $streakLabel. $stateLabel.',
      onTap: onToggle,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, width: 1.2),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.all(16),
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
                          const SizedBox(height: 5),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                streak > 0
                                    ? Icons.local_fire_department_rounded
                                    : Icons.auto_awesome_rounded,
                                size: 16,
                                color: streak > 0
                                    ? scheme.tertiary
                                    : scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  streakLabel,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _CheckCircle(completed: completed),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckCircle extends StatelessWidget {
  const _CheckCircle({required this.completed});

  final bool completed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: completed ? scheme.primary : Colors.transparent,
        border: Border.all(
          color: completed ? scheme.primary : scheme.outline,
          width: 2.2,
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: completed
            ? Icon(
                Icons.check_rounded,
                key: const ValueKey<String>('done'),
                size: 24,
                color: scheme.onPrimary,
              )
            : const SizedBox.shrink(key: ValueKey<String>('todo')),
      ),
    );
  }
}

class _AddHabitButton extends StatelessWidget {
  const _AddHabitButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.add_rounded),
        label: Text(label),
      ),
    );
  }
}
