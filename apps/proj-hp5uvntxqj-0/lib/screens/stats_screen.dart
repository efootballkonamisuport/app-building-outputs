import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../widgets/empty_state.dart';
import '../widgets/page_padding.dart';
import '../widgets/progress_ring.dart';
import '../widgets/section_header.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key, required this.onOpenHabits});

  final VoidCallback onOpenHabits;

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final double hPad = horizontalPagePadding(context);
    final DateTime today = store.today;
    final List<Habit> habits = store.habits;

    if (habits.isEmpty) {
      return CustomScrollView(
        key: const Key('stats-screen'),
        slivers: <Widget>[
          const SliverAppBar.large(title: Text('التقدم')),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 28),
            sliver: SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.insights_rounded,
                title: 'لا توجد بيانات بعد',
                message:
                    'أضف عادة وابدأ بتسجيل إنجازاتك، ثم ستظهر هنا سلاسلك ونسبة تقدمك.',
                actionLabel: 'الذهاب إلى عاداتي',
                actionIcon: Icons.checklist_rounded,
                onAction: onOpenHabits,
              ),
            ),
          ),
        ],
      );
    }

    final List<DailyProgress> recent = store.recentProgress(7);
    final int weekCompleted = recent.fold<int>(
      0,
      (int sum, DailyProgress day) => sum + day.completed,
    );
    final int weekScheduled = recent.fold<int>(
      0,
      (int sum, DailyProgress day) => sum + day.scheduled,
    );
    final double weekRate = weekScheduled == 0
        ? 0
        : weekCompleted / weekScheduled;
    final int weekPercent = (weekRate * 100).round();
    final int bestCurrent = store.bestCurrentStreak;
    final int bestEver = store.bestEverStreak;

    return CustomScrollView(
      key: const Key('stats-screen'),
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('التقدم')),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 20),
          sliver: SliverToBoxAdapter(
            child: _WeekHero(
              rate: weekRate,
              percent: weekPercent,
              completed: weekCompleted,
              scheduled: weekScheduled,
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 24),
          sliver: SliverToBoxAdapter(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double cardWidth = (constraints.maxWidth - 12) / 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: <Widget>[
                    SizedBox(
                      width: cardWidth,
                      child: _StatCard(
                        icon: Icons.local_fire_department_rounded,
                        tint: const Color(0xFFB45309),
                        label: 'أطول سلسلة حالية',
                        value: _daysValue(bestCurrent),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _StatCard(
                        icon: Icons.emoji_events_outlined,
                        tint: AppPalette.seed,
                        label: 'أفضل سلسلة',
                        value: _daysValue(bestEver),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _StatCard(
                        icon: Icons.task_alt_rounded,
                        tint: const Color(0xFF0E7490),
                        label: 'إجمالي الإنجازات',
                        value: '${store.totalCompletions}',
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _StatCard(
                        icon: Icons.checklist_rounded,
                        tint: const Color(0xFF7C3AED),
                        label: 'عادات نشطة',
                        value: '${store.activeHabitCount}',
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 10),
          sliver: const SliverToBoxAdapter(
            child: SectionHeader(
              title: 'نظرة على آخر ٧ أيام',
              subtitle: 'نسبة الإنجاز اليومية',
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 24),
          sliver: SliverToBoxAdapter(
            child: _WeeklyChart(days: recent, today: today),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 10),
          sliver: SliverToBoxAdapter(
            child: SectionHeader(
              title: 'حسب العادة',
              subtitle: 'تقدمك خلال الأسبوع الحالي',
              trailing: Text(
                '${habits.length}',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w800,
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
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == habits.length - 1 ? 0 : 10,
                ),
                child: _HabitStatCard(
                  habit: habit,
                  stats: store.weeklyStatsFor(habit),
                  streak: habit.currentStreak(today),
                ),
              );
            }, childCount: habits.length),
          ),
        ),
      ],
    );
  }
}

String _daysValue(int days) {
  if (days == 0) {
    return '0';
  }
  if (days == 1) {
    return 'يوم واحد';
  }
  if (days == 2) {
    return 'يومان';
  }
  if (days <= 10) {
    return '$days أيام';
  }
  return '$days يوماً';
}

String _shortDaysValue(int days) {
  if (days == 0) {
    return 'ابدأ';
  }
  if (days == 1) {
    return 'يوم';
  }
  if (days == 2) {
    return 'يومان';
  }
  if (days <= 10) {
    return '$days أيام';
  }
  return '$days يوماً';
}

class _WeekHero extends StatelessWidget {
  const _WeekHero({
    required this.rate,
    required this.percent,
    required this.completed,
    required this.scheduled,
  });

  final double rate;
  final int percent;
  final int completed;
  final int scheduled;

  String get _headline {
    if (scheduled == 0) {
      return 'أسبوعك يبدأ الآن';
    }
    if (rate >= 0.8) {
      return 'أسبوع ممتاز';
    }
    if (rate >= 0.5) {
      return 'أسبوع متوازن';
    }
    if (completed > 0) {
      return 'بداية جيدة';
    }
    return 'أسبوع جديد';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color onContainer = scheme.onPrimaryContainer;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: <Widget>[
          PositionedDirectional(
            top: -50,
            start: -40,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: scheme.tertiary.withValues(alpha: 0.12),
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
                  size: 104,
                  strokeWidth: 10,
                  color: scheme.primary,
                  backgroundColor: onContainer.withValues(alpha: 0.12),
                  semanticsLabel: 'نسبة إنجاز آخر سبعة أيام',
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$percent%',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: onContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'إنجاز آخر ٧ أيام',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: onContainer.withValues(alpha: 0.8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _headline,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: onContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        scheduled == 0
                            ? 'لا توجد عادات مجدولة في هذه الأيام.'
                            : 'أكملت $completed من أصل $scheduled فرصة خلال الأسبوع.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: onContainer.withValues(alpha: 0.82),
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.tint,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color tint;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 21, color: tint),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.days, required this.today});

  final List<DailyProgress> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color success = AppPalette.success(theme.brightness);
    final String todayKey = dayKey(today);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: <Widget>[
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'كل عمود يمثل يوماً، والرقم نسبة الإنجاز',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 216,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: days.map((DailyProgress progress) {
                final bool isToday = dayKey(progress.date) == todayKey;
                final Color barColor;
                if (progress.completed == 0) {
                  barColor = scheme.outlineVariant;
                } else if (progress.rate >= 0.8) {
                  barColor = success;
                } else {
                  barColor = scheme.primary;
                }
                final double target = progress.completed == 0
                    ? 0.06
                    : progress.rate < 0.06
                    ? 0.06
                    : progress.rate;
                final String dayText = isToday
                    ? 'اليوم'
                    : weekdayName(progress.date.weekday);
                final String tip =
                    '$dayText: ${progress.completed} من ${progress.scheduled}';

                return Expanded(
                  child: Tooltip(
                    message: tip,
                    child: Semantics(
                      label: tip,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          children: <Widget>[
                            Text(
                              '${(progress.rate * 100).round()}%',
                              maxLines: 1,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isToday
                                    ? scheme.primary
                                    : scheme.onSurfaceVariant,
                                fontWeight: isToday
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween<double>(end: target),
                                  duration: const Duration(milliseconds: 520),
                                  curve: Curves.easeOutCubic,
                                  builder:
                                      (
                                        BuildContext context,
                                        double animated,
                                        Widget? _,
                                      ) {
                                        return FractionallySizedBox(
                                          heightFactor: animated,
                                          widthFactor: 0.56,
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              color: barColor,
                                              borderRadius:
                                                  BorderRadius.circular(99),
                                            ),
                                          ),
                                        );
                                      },
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              weekdayShortName(progress.date.weekday),
                              maxLines: 1,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isToday
                                    ? scheme.primary
                                    : scheme.onSurfaceVariant,
                                fontWeight: isToday
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitStatCard extends StatelessWidget {
  const _HabitStatCard({
    required this.habit,
    required this.stats,
    required this.streak,
  });

  final Habit habit;
  final WeeklyHabitStats stats;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = Color(habit.colorValue);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  habit.emoji,
                  style: const TextStyle(fontSize: 22, height: 1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      stats.scheduled == 0
                          ? 'لا أيام مجدولة هذا الأسبوع'
                          : 'أنجزت ${stats.completed} من ${stats.scheduled} هذا الأسبوع',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.local_fire_department_rounded,
                      size: 16,
                      color: accent,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      _shortDaysValue(streak),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: stats.rate),
              duration: const Duration(milliseconds: 520),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double value, Widget? _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: accent,
                  semanticsLabel: 'نسبة إنجاز ${habit.title} هذا الأسبوع',
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
