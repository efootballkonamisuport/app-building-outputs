import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/common.dart';
import '../widgets/habit_form_sheet.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key, required this.controller});

  final HabitController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (controller.habits.isEmpty) {
      return CustomScrollView(
        primary: false,
        slivers: <Widget>[
          SliverAppBar.large(
            pinned: true,
            title: const Text('تقدّمي'),
            backgroundColor: scheme.surface,
            surfaceTintColor: Colors.transparent,
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            sliver: SliverToBoxAdapter(
              child: CalmEmptyCard(
                icon: Icons.insights_rounded,
                title: 'تقدّمك يبدأ من عادة',
                message: 'أضف عادة واحدة وسنبدأ بتتبّع سلسلتك ونسبة التزامك هنا.',
                action: FilledButton.icon(
                  onPressed: () {
                    openHabitForm(context, controller);
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('إضافة عادة'),
                ),
              ),
            ),
          ),
        ],
      );
    }

    final today = controller.today;
    final recentSeven = controller.recentDays(7);
    final weekCompleted = recentSeven.fold<int>(0, (sum, day) => sum + day.completed);
    final weekScheduled = recentSeven.fold<int>(0, (sum, day) => sum + day.scheduled);
    final weekPercent =
        weekScheduled == 0 ? 0 : ((weekCompleted / weekScheduled) * 100).round();
    final overallPercent = (controller.overallCompletionRate * 100).round();
    final topHabits = controller.topHabits.take(3).toList();

    final weekStart = addDays(
      today,
      -((today.weekday - DateTime.saturday + 7) % 7),
    );
    final gridStart = addDays(weekStart, -21);
    final heatmapDays =
        List<DateTime>.generate(28, (index) => addDays(gridStart, index));
    const heatmapHeaders = <int>[
      DateTime.saturday,
      DateTime.sunday,
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
    ];

    final children = <Widget>[
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: _StatCard(
                icon: Icons.local_fire_department_rounded,
                iconBackground: scheme.tertiaryContainer,
                iconForeground: scheme.onTertiaryContainer,
                value: formatStreakDays(controller.bestCurrentStreak),
                label: 'أطول سلسلة حالية',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.percent_rounded,
                iconBackground: scheme.primaryContainer,
                iconForeground: scheme.onPrimaryContainer,
                value: '$overallPercent%',
                label: 'نسبة الالتزام',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: _StatCard(
                icon: Icons.task_alt_rounded,
                iconBackground: scheme.secondaryContainer,
                iconForeground: scheme.onSecondaryContainer,
                value: '${controller.totalCompletions}',
                label: 'إجمالي الإنجازات',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.track_changes_rounded,
                iconBackground: scheme.surfaceContainerHighest,
                iconForeground: scheme.primary,
                value: '${controller.habits.length}',
                label: 'العادات النشطة',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 28),
      const SectionHeader(title: 'آخر 7 أيام'),
      const SizedBox(height: 12),
      SurfaceCard(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        radius: 24,
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                TonalIcon(
                  icon: Icons.bar_chart_rounded,
                  background: scheme.primaryContainer,
                  foreground: scheme.onPrimaryContainer,
                  size: 40,
                  iconSize: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'إيقاع الأسبوع',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'أنجزت $weekCompleted من $weekScheduled',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                PercentText(
                  percent: weekPercent,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                for (final day in recentSeven)
                  Expanded(
                    child: _WeekBar(
                      progress: day,
                      isToday: isSameDay(day.date, today),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 28),
      const SectionHeader(
        title: 'سجل الالتزام',
        trailing: _MutedCaption('4 أسابيع'),
      ),
      const SizedBox(height: 12),
      SurfaceCard(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        radius: 24,
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                for (final day in heatmapHeaders)
                  Expanded(
                    child: Center(
                      child: Text(
                        weekdayLetter(day),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: heatmapDays.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 7,
                crossAxisSpacing: 7,
              ),
              itemBuilder: (context, index) {
                final day = heatmapDays[index];
                return _HeatmapCell(
                  day: day,
                  progress: controller.dayProgress(day),
                  today: today,
                );
              },
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: <Widget>[
                _LegendItem(color: scheme.primary, label: 'مكتمل'),
                _LegendItem(color: scheme.primaryContainer, label: 'جزئي'),
                _LegendItem(color: scheme.surfaceContainerHigh, label: 'لم يبدأ'),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 28),
      const SectionHeader(title: 'الأكثر التزاماً'),
      const SizedBox(height: 12),
      SurfaceCard(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        radius: 24,
        child: Column(
          children: <Widget>[
            for (var index = 0; index < topHabits.length; index++) ...<Widget>[
              if (index > 0)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(),
                ),
              _TopHabitRow(
                habit: topHabits[index],
                rate: controller.completionRateFor(topHabits[index]),
                streak: controller.currentStreak(topHabits[index]),
              ),
            ],
          ],
        ),
      ),
    ];

    return CustomScrollView(
      primary: false,
      slivers: <Widget>[
        SliverAppBar.large(
          pinned: true,
          title: const Text('تقدّمي'),
          backgroundColor: scheme.surface,
          surfaceTintColor: Colors.transparent,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          sliver: SliverList(delegate: SliverChildListDelegate(children)),
        ),
      ],
    );
  }
}

class _MutedCaption extends StatelessWidget {
  const _MutedCaption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconBackground,
    required this.iconForeground,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconForeground;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TonalIcon(
            icon: icon,
            background: iconBackground,
            foreground: iconForeground,
            size: 40,
            iconSize: 22,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                maxLines: 1,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekBar extends StatelessWidget {
  const _WeekBar({required this.progress, required this.isToday});

  final DayProgress progress;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (progress.ratio * 100).round();
    return Semantics(
      label: '${weekdayName(progress.date.weekday)}: $percent بالمئة',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              height: 22,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '$percent%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 92,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: <Widget>[
                  Container(
                    width: 18,
                    height: 92,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(
                      begin: 0,
                      end: progress.ratio.clamp(0.0, 1.0).toDouble(),
                    ),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return Container(
                        width: 18,
                        height: 92 * value,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: isToday ? scheme.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                weekdayLetter(progress.date.weekday),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isToday ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeatmapCell extends StatelessWidget {
  const _HeatmapCell({
    required this.day,
    required this.progress,
    required this.today,
  });

  final DateTime day;
  final DayProgress progress;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isFuture = day.isAfter(today);
    final Color background;
    final Color foreground;
    if (isFuture) {
      background = scheme.surfaceContainerLow;
      foreground = scheme.onSurfaceVariant.withValues(alpha: 0.45);
    } else if (progress.scheduled == 0 || progress.completed == 0) {
      background = scheme.surfaceContainerHigh;
      foreground = scheme.onSurfaceVariant;
    } else if (progress.ratio >= 1) {
      background = scheme.primary;
      foreground = scheme.onPrimary;
    } else {
      background = scheme.primaryContainer;
      foreground = scheme.onPrimaryContainer;
    }

    final semanticLabel = isFuture
        ? '${weekdayName(day.weekday)} ${day.day}: قادم'
        : '${weekdayName(day.weekday)} ${day.day}: ${progress.completed} من ${progress.scheduled}';
    final tooltip = isFuture
        ? 'لم يأتِ بعد'
        : '${formatWeekdayDate(day)}: ${progress.completed} من ${progress.scheduled}';

    return Semantics(
      label: semanticLabel,
      child: Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        child: Container(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(10),
            border: isFuture
                ? Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55))
                : null,
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${day.day}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _TopHabitRow extends StatelessWidget {
  const _TopHabitRow({
    required this.habit,
    required this.rate,
    required this.streak,
  });

  final Habit habit;
  final double rate;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (rate * 100).round();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        HabitIconBadge(habit: habit, size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PercentText(
                    percent: percent,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: rate.clamp(0.0, 1.0).toDouble(),
                  minHeight: 7,
                  backgroundColor: scheme.surfaceContainerHigh,
                  color: HabitPalette.strong(habit.colorIndex, theme.brightness),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'السلسلة الحالية: ${formatStreakDays(streak)}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
