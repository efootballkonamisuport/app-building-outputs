import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_card.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/page_padding.dart';
import '../widgets/section_header.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  Future<void> _openEditor(BuildContext context, {Habit? habit}) async {
    final bool? changed = await showHabitEditor(context, habit: habit);
    if (changed == true && context.mounted) {
      _showMessage(
        context,
        habit == null ? 'تمت إضافة العادة' : 'تم تحديث العادات',
      );
    }
  }

  Future<void> _deleteHabit(
    BuildContext context,
    HabitStore store,
    Habit habit,
  ) async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('حذف العادة؟'),
          content: Text('سيختفي سجل «${habit.title}» نهائياً من إحصاءاتك.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('حذف'),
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
    if (context.mounted) {
      _showMessage(context, 'تم حذف العادة');
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final HabitStore store = HabitScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double hPad = horizontalPagePadding(context);
    final List<Habit> habits = store.habits;

    return CustomScrollView(
      key: const Key('habits-screen'),
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('عاداتي')),
        if (habits.isEmpty)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 28),
            sliver: SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.flag_outlined,
                title: 'لا توجد عادات بعد',
                message:
                    'أضف عادة تحبها، حدد أيامها، ثم عد إلى اليوم لتسجيل أول إنجاز.',
                actionLabel: 'إضافة أول عادة',
                onAction: () => _openEditor(context),
              ),
            ),
          )
        else ...<Widget>[
          SliverPadding(
            padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 22),
            sliver: SliverToBoxAdapter(
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('new-habit-button'),
                  onPressed: () => _openEditor(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('عادة جديدة'),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 10),
            sliver: SliverToBoxAdapter(
              child: SectionHeader(
                title: 'كل العادات',
                subtitle: habits.length == 1
                    ? 'عادة واحدة نشطة'
                    : '${habits.length} عادات نشطة',
                trailing: Icon(
                  Icons.touch_app_outlined,
                  size: 20,
                  color: scheme.onSurfaceVariant,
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
                final int streak = habit.currentStreak(store.today);
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == habits.length - 1 ? 0 : 10,
                  ),
                  child: HabitCard(
                    key: ValueKey<String>('manage-habit-${habit.id}'),
                    habit: habit,
                    today: store.today,
                    subtitle: _manageSubtitle(streak),
                    showWeekMarks: true,
                    onTap: () => _openEditor(context, habit: habit),
                    trailing: PopupMenuButton<String>(
                      key: ValueKey<String>('habit-menu-${habit.id}'),
                      tooltip: 'خيارات العادة',
                      icon: Icon(
                        Icons.more_vert_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                      onSelected: (String value) {
                        if (value == 'edit') {
                          _openEditor(context, habit: habit);
                        } else if (value == 'delete') {
                          _deleteHabit(context, store, habit);
                        }
                      },
                      itemBuilder: (BuildContext menuContext) {
                        return <PopupMenuEntry<String>>[
                          const PopupMenuItem<String>(
                            value: 'edit',
                            child: Row(
                              children: <Widget>[
                                Icon(Icons.edit_outlined, size: 20),
                                SizedBox(width: 10),
                                Text('تعديل'),
                              ],
                            ),
                          ),
                          PopupMenuItem<String>(
                            value: 'delete',
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  Icons.delete_outline_rounded,
                                  size: 20,
                                  color: scheme.error,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'حذف',
                                  style: TextStyle(color: scheme.error),
                                ),
                              ],
                            ),
                          ),
                        ];
                      },
                    ),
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

String _manageSubtitle(int streak) {
  if (streak == 0) {
    return 'ابدأ سلسلتك اليوم';
  }
  if (streak == 1) {
    return 'سلسلة حالية: يوم واحد';
  }
  if (streak == 2) {
    return 'سلسلة حالية: يومان';
  }
  if (streak <= 10) {
    return 'سلسلة حالية: $streak أيام';
  }
  return 'سلسلة حالية: $streak يوماً';
}
