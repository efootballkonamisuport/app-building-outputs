import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../state/habit_store_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitStoreScope.of(context);
    final List<Habit> habits = store.habits;

    if (habits.isEmpty) {
      return CustomScrollView(
        slivers: <Widget>[
          _buildAppBar(context),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: EmptyState(
                icon: Icons.checklist_rounded,
                title: 'No habits yet',
                message:
                    'Add something small you can repeat each day. You can edit or remove it whenever you like.',
                actionLabel: 'Create a habit',
                onAction: () => showHabitEditorSheet(context),
              ),
            ),
          ),
        ],
      );
    }

    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final DateTime today = store.today;
    final List<Widget> children = <Widget>[
      _HabitsSummaryCard(
        habitCount: habits.length,
        weeklyCheckIns: store.weeklyCompleted,
      ),
      const SizedBox(height: 16),
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: () => showHabitEditorSheet(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('New habit'),
        ),
      ),
      const SizedBox(height: 24),
      Semantics(
        header: true,
        child: Text(
          'Your daily habits',
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: scheme.onSurface,
          ),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'Tap a habit to edit it. Use the menu to delete it.',
        style: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 12),
      for (int index = 0; index < habits.length; index++) ...<Widget>[
        if (index > 0) const SizedBox(height: 8),
        _HabitListTile(
          habit: habits[index],
          doneToday: store.isCompleted(habits[index].id, today),
          streak: store.currentStreak(habits[index].id),
          onEdit: () => showHabitEditorSheet(context, habit: habits[index]),
          onDelete: () => _confirmDelete(context, store, habits[index]),
        ),
      ],
    ];

    return CustomScrollView(
      slivers: <Widget>[
        _buildAppBar(context),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(children: children),
        ),
      ],
    );
  }

  SliverAppBar _buildAppBar(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SliverAppBar.large(
      pinned: true,
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: const Text('Habits'),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    HabitStore store,
    Habit habit,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        final ColorScheme dialogScheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: dialogScheme.error),
          title: const Text('Delete this habit?'),
          content: Text(
            '"${habit.name}" and its check-in history will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: dialogScheme.error,
                foregroundColor: dialogScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete habit'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }
    store.deleteHabit(habit.id);
    HapticFeedback.mediumImpact();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('"${habit.name}" deleted')));
  }
}

class _HabitsSummaryCard extends StatelessWidget {
  const _HabitsSummaryCard({
    required this.habitCount,
    required this.weeklyCheckIns,
  });

  final int habitCount;
  final int weeklyCheckIns;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String habitLabel =
        habitCount == 1 ? '1 daily habit' : '$habitCount daily habits';
    final String weeklyLabel = weeklyCheckIns == 0
        ? 'No check-ins in the last 7 days yet.'
        : '$weeklyCheckIns check-ins in the last 7 days.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_awesome_rounded,
              color: scheme.onPrimaryContainer,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  habitLabel,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  weeklyLabel,
                  style: textTheme.bodyMedium?.copyWith(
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

enum _HabitMenuAction { edit, delete }

class _HabitListTile extends StatelessWidget {
  const _HabitListTile({
    required this.habit,
    required this.doneToday,
    required this.streak,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final bool doneToday;
  final int streak;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String detail =
        '${habit.part.label}${streak > 0 ? ' · $streak-day streak' : ''}';

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  habit.icon,
                  size: 24,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        _TodayStatusPill(doneToday: doneToday),
                        Text(
                          detail,
                          style: textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_HabitMenuAction>(
                tooltip: 'Options for ${habit.name}',
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                onSelected: (_HabitMenuAction action) {
                  if (action == _HabitMenuAction.edit) {
                    onEdit();
                  } else {
                    onDelete();
                  }
                },
                itemBuilder: (BuildContext context) =>
                    const <PopupMenuEntry<_HabitMenuAction>>[
                  PopupMenuItem<_HabitMenuAction>(
                    value: _HabitMenuAction.edit,
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.edit_outlined),
                        SizedBox(width: 12),
                        Flexible(child: Text('Edit habit')),
                      ],
                    ),
                  ),
                  PopupMenuItem<_HabitMenuAction>(
                    value: _HabitMenuAction.delete,
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.delete_outline_rounded),
                        SizedBox(width: 12),
                        Flexible(child: Text('Delete habit')),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayStatusPill extends StatelessWidget {
  const _TodayStatusPill({required this.doneToday});

  final bool doneToday;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppSemanticColors semantic = AppSemanticColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color foreground =
        doneToday ? semantic.onSuccessContainer : scheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: doneToday
            ? semantic.successContainer
            : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            doneToday
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 16,
            color: foreground,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              doneToday ? 'Done today' : 'Not done today',
              style: textTheme.labelMedium?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
