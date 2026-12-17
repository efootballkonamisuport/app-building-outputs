import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_card.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/page_padding.dart';
import '../widgets/progress_ring.dart';
import '../widgets/section_header.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  Future<void> _openEditor(BuildContext context) async {
    final bool? added = await showHabitEditor(context);
    if (added == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('تمت إضافة العادة إلى يومك')),
        );
    }
  }

  void _toggleHabit(
    HabitStore store,
    Habit habit,
    DateTime today,
  ) {
    final bool nowDone = store.toggleCompletion(habit.id, today);
    if (nowDone) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double hPad = horizontalPagePadding(context);
    final DateTime today = store.today;
    final DateTime now = store.now;

    final List<Habit> due = store.habitsForDate(today);
    final Map<String, int> originalOrder = <String, int>{
      for (int i = 0; i < due.length; i++) due[i].id: i,
    };
    final List<Habit> habits = List<Habit>.of(due)
      ..sort((Habit a, Habit b) {
        final int doneA = a.isCompletedOn(today) ? 1 : 0;
        final int doneB = b.isCompletedOn(today) ? 1 : 0;
        if (doneA != doneB) {
          return doneA - doneB;
        }
        return originalOrder[a.id]!.compareTo(originalOrder[b.id]!);
      });

    final int total = habits.length;
    final int done = store.completedCountOn(today);
    final double rate = total == 0 ? 0 : done / total;
    final int percent = (rate * 100).round();

    return CustomScrollView(
      key: const Key('today-screen'),
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('اليوم'),
          actions: <Widget>[
            IconButton(
              key: const Key('add-habit-today'),
              onPressed: () => _openEditor(context),
              tooltip: 'إضافة عادة',
              icon: const Icon(Icons.add_rounded),
            ),
            const SizedBox(width: 4),
          ],
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(hPad, 2, hPad, 16),
          sliver: SliverToBoxAdapter(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                _InfoPill(
                  icon: Icons.calendar_today_rounded,
                  label: formatFullDate(today),
                ),
                const _InfoPill(
                  icon: Icons.cloud_off_rounded,
                  label: 'يعمل دون اتصال',
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 24),
          sliver: SliverToBoxAdapter(
            child: _DailySummaryCard(
              greeting: greetingFor(now),
              done: done,
              total: total,
              rate: rate,
              percent: percent,
            ),
          ),
        ),
        if (total == 0)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 28),
            sliver: SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.wb_sunny_outlined,
                title: 'يومك هادئ بلا عادات',
                message:
                    'ابدأ بعادة صغيرة واحدة، وسجّل إنجازك بضغطة واحدة كل يوم.',
                actionLabel: 'إضافة عادة',
                onAction: () => _openEditor(context),
              ),
            ),
          )
        else ...<Widget>[
          SliverPadding(
            padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 10),
            sliver: SliverToBoxAdapter(
              child: SectionHeader(
                title: 'عادات اليوم',
                subtitle: 'اضغط على أي عادة لتسجيل إنجازها',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '$done من $total',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 28),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((
                BuildContext context,
                int index,
              ) {
                final Habit habit = habits[index];
                final bool isDone = habit.isCompletedOn(today);
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == habits.length - 1 ? 0 : 10,
                  ),
                  child: HabitCard(
                    key: ValueKey<String>('today-habit-${habit.id}'),
                    habit: habit,
                    today: today,
                    completed: isDone,
                    subtitle: isDone
                        ? 'تم اليوم، أحسنت • ${_streakPhrase(habit.currentStreak(today))}'
                        : 'اضغط لتسجيل الإنجاز • ${_streakPhrase(habit.currentStreak(today))}',
                    onTap: () => _toggleHabit(store, habit, today),
                    onToggle: () => _toggleHabit(store, habit, today),
                  ),
                );
              }, childCount: habits.length),
            ),
          ),
        ],
      ],
    );
  }
}

String _streakPhrase(int streak) {
  if (streak == 0) {
    return 'ابدأ سلسلتك';
  }
  if (streak == 1) {
    return 'سلسلة يوم واحد';
  }
  if (streak == 2) {
    return 'سلسلة يومان';
  }
  if (streak <= 10) {
    return 'سلسلة $streak أيام';
  }
  return 'سلسلة $streak يوماً';
}

String _totalHabitWord(int total) {
  if (total == 1) {
    return 'عادة واحدة';
  }
  if (total == 2) {
    return 'عادتين';
  }
  if (total <= 10) {
    return '$total عادات';
  }
  return '$total عادة';
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DailySummaryCard extends StatelessWidget {
  const _DailySummaryCard({
    required this.greeting,
    required this.done,
    required this.total,
    required this.rate,
    required this.percent,
  });

  final String greeting;
  final int done;
  final int total;
  final double rate;
  final int percent;

  String get _message {
    if (total == 0) {
      return 'أضف عادة جديدة لتبدأ يومك بهدوء.';
    }
    if (done == total) {
      return 'يوم مكتمل! استمر بهذا الإيقاع.';
    }
    if (done == 0) {
      return 'ابدأ بعادة واحدة، والباقي يأتي بسهولة.';
    }
    if (rate >= 0.5) {
      return 'أنجزت أكثر من النصف، بقي القليل.';
    }
    return 'خطوة صغيرة الآن تصنع فرقاً كبيراً.';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color primaryText = scheme.onPrimaryContainer;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: <Widget>[
          PositionedDirectional(
            top: -62,
            end: -42,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
            ),
          ),
          PositionedDirectional(
            bottom: -70,
            start: -30,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: scheme.tertiary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: <Widget>[
                ProgressRing(
                  value: rate,
                  size: 96,
                  strokeWidth: 9,
                  color: scheme.primary,
                  backgroundColor: primaryText.withValues(alpha: 0.12),
                  semanticsLabel: 'نسبة إنجاز اليوم',
                  child: Text(
                    '$percent%',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: primaryText,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        greeting,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: primaryText,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        total == 0
                            ? 'لا توجد عادات مجدولة اليوم'
                            : 'أنجزت $done من ${_totalHabitWord(total)} اليوم',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: primaryText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _message,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: primaryText.withValues(alpha: 0.82),
                        ),
                      ),
                    ],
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
