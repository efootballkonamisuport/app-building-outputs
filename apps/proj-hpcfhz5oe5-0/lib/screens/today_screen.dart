import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_controller.dart';
import '../theme/app_theme.dart';
import '../utils/date_helpers.dart';
import '../widgets/common.dart';
import '../widgets/habit_card.dart';
import '../widgets/habit_form_sheet.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.controller});

  final HabitController controller;

  Future<void> _toggle(
    BuildContext context,
    Habit habit,
  ) async {
    final wasDone = controller.isCompletedOn(habit, controller.today);
    if (controller.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
    await controller.toggleHabit(habit.id);
    if (!context.mounted) {
      return;
    }
    if (!wasDone && controller.allTodayDone) {
      if (controller.hapticsEnabled) {
        HapticFeedback.mediumImpact();
      }
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(content: Text('أكملت جميع عادات اليوم. يوم رائع!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = controller.today;
    final todayHabits = controller.todayHabits;
    final total = todayHabits.length;
    final completed =
        todayHabits.where((habit) => controller.isCompletedOn(habit, today)).length;
    final pending = todayHabits
        .where((habit) => !controller.isCompletedOn(habit, today))
        .toList();
    final done = todayHabits
        .where((habit) => controller.isCompletedOn(habit, today))
        .toList();
    final hasAnyHabits = controller.habits.isNotEmpty;

    final children = <Widget>[
      _GreetingHeader(today: today),
      const SizedBox(height: 20),
      _DailyHeroCard(completed: completed, total: total),
      const SizedBox(height: 20),
      WeekOverviewCard(controller: controller, today: today),
      const SizedBox(height: 26),
      SectionHeader(
        title: 'عادات اليوم',
        trailing: total > 0
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$completed من $total',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            : null,
      ),
      const SizedBox(height: 12),
    ];

    if (todayHabits.isEmpty) {
      if (!hasAnyHabits) {
        children.add(
          CalmEmptyCard(
            icon: Icons.checklist_rounded,
            title: 'ابدأ عادتك الأولى',
            message: 'اختر عادة صغيرة ومحددة، وسنبقى معك خطوة بخطوة.',
            action: FilledButton.icon(
              onPressed: () {
                openHabitForm(context, controller);
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('أضف عادة جديدة'),
            ),
          ),
        );
      } else {
        children.add(
          const CalmEmptyCard(
            icon: Icons.self_improvement_rounded,
            title: 'يوم راحة',
            message: 'لا توجد عادات مجدولة اليوم. استمتع بوقتك، أو أضف عادة جديدة لتبدأ بها.',
          ),
        );
      }
    } else {
      for (final habit in pending) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TodayHabitCard(
              habit: habit,
              done: false,
              streak: controller.currentStreak(habit),
              onToggle: () => _toggle(context, habit),
              onEdit: () => openHabitForm(context, controller, habit: habit),
            ),
          ),
        );
      }
      if (pending.isNotEmpty && done.isNotEmpty) {
        children.add(const SizedBox(height: 2));
        children.add(_DoneDivider(count: done.length));
        children.add(const SizedBox(height: 10));
      }
      for (final habit in done) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TodayHabitCard(
              habit: habit,
              done: true,
              streak: controller.currentStreak(habit),
              onToggle: () => _toggle(context, habit),
              onEdit: () => openHabitForm(context, controller, habit: habit),
            ),
          ),
        );
      }
    }

    if (hasAnyHabits) {
      children.add(const SizedBox(height: 8));
      children.add(
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () {
              openHabitForm(context, controller);
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('إضافة عادة جديدة'),
          ),
        ),
      );
    }

    return CustomScrollView(
      primary: false,
      slivers: <Widget>[
        SliverAppBar.large(
          pinned: true,
          title: const Text('عاداتي'),
          backgroundColor: scheme.surface,
          surfaceTintColor: Colors.transparent,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 32),
          sliver: SliverList(delegate: SliverChildListDelegate(children)),
        ),
      ],
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final greeting = DateTime.now().hour < 12 ? 'صباح الخير' : 'مساء الخير';
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                greeting,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                formatFullArabicDate(today),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(Icons.eco_rounded, size: 26, color: scheme.onPrimaryContainer),
        ),
      ],
    );
  }
}

class _DailyHeroCard extends StatelessWidget {
  const _DailyHeroCard({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = total == 0 ? 0.0 : completed / total;
    final percent = (ratio * 100).round();

    final String headline;
    final String motivation;
    if (total == 0) {
      headline = 'لا عادات مجدولة اليوم';
      motivation = 'أضف عادة جديدة أو استمتع بيوم راحة.';
    } else if (completed == total) {
      headline = 'أنجزت كل عادات اليوم';
      motivation = 'يوم مكتمل. حافظ على هذا الإيقاع.';
    } else if (completed == 0) {
      headline = 'أنجزت 0 من $total عادات';
      motivation = 'ابدأ بعادة واحدة، والباقي يأتي تلقائياً.';
    } else {
      headline = 'أنجزت $completed من $total عادات';
      motivation = ratio >= 0.5
          ? 'قطعت أكثر من النصف. أكمل ما تبقّى.'
          : 'خطوة صغيرة الآن تصنع فرقاً كبيراً.';
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[Color(0xFF1B7359), Color(0xFF0B4033)],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF0B4033).withValues(
              alpha: theme.brightness == Brightness.dark ? 0.30 : 0.22,
            ),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -48,
            left: -34,
            child: Container(
              width: 152,
              height: 152,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            bottom: -62,
            right: -34,
            child: Container(
              width: 176,
              height: 176,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'إنجاز اليوم',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppTheme.heroText.withValues(alpha: 0.90),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        headline,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: AppTheme.heroText,
                          fontSize: 22,
                          height: 1.35,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        motivation,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.heroText.withValues(alpha: 0.90),
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                _ProgressRing(ratio: ratio, percent: percent),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.ratio, required this.percent});

  final double ratio;
  final int percent;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'نسبة إنجاز اليوم $percent بالمئة',
      child: ExcludeSemantics(
        child: SizedBox(
          width: 88,
          height: 88,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              SizedBox.expand(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: ratio.clamp(0.0, 1.0)),
                  duration: const Duration(milliseconds: 550),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return CircularProgressIndicator(
                      value: value,
                      strokeWidth: 8,
                      strokeCap: StrokeCap.round,
                      backgroundColor: AppTheme.heroText.withValues(alpha: 0.18),
                      color: AppTheme.heroAccent,
                    );
                  },
                ),
              ),
              SizedBox(
                width: 58,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '$percent%',
                      style: const TextStyle(
                        color: AppTheme.heroText,
                        fontSize: 20,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DoneDivider extends StatelessWidget {
  const _DoneDivider({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: <Widget>[
        Icon(Icons.check_circle_rounded, size: 18, color: scheme.primary),
        const SizedBox(width: 6),
        Text(
          'تم إنجازها',
          style: theme.textTheme.titleSmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$count',
            style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Divider(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
            thickness: 1,
          ),
        ),
      ],
    );
  }
}
