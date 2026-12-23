import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_controller.dart';
import '../widgets/common.dart';
import '../widgets/habit_card.dart';
import '../widgets/habit_form_sheet.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key, required this.controller});

  final HabitController controller;

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  HabitTimeSlot? _filter;

  void _setFilter(HabitTimeSlot? slot) {
    if (_filter == slot) {
      return;
    }
    if (widget.controller.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
    setState(() => _filter = slot);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final controller = widget.controller;
    final allHabits = controller.habits;
    final filtered = _filter == null
        ? allHabits
        : allHabits.where((habit) => habit.timeSlot == _filter).toList();

    final content = <Widget>[];

    if (allHabits.isEmpty) {
      content.add(
        CalmEmptyCard(
          icon: Icons.track_changes_rounded,
          title: 'ابدأ عادة جديدة',
          message: 'العادات الصغيرة المتكررة تصنع فرقاً كبيراً. أضف أول عادة لك وابدأ اليوم.',
          action: FilledButton.icon(
            onPressed: () {
              openHabitForm(context, controller);
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('أضف عادتك الأولى'),
          ),
        ),
      );
    } else {
      if (filtered.isEmpty) {
        content.add(
          CalmEmptyCard(
            icon: Icons.filter_alt_off_rounded,
            title: 'لا توجد عادات في هذا الوقت',
            message: 'جرّب تصنيفاً آخر، أو أضف عادة جديدة تناسب هذا الوقت من يومك.',
            action: OutlinedButton.icon(
              onPressed: () => _setFilter(null),
              icon: const Icon(Icons.grid_view_rounded),
              label: const Text('عرض كل العادات'),
            ),
          ),
        );
      } else {
        for (final slot in HabitTimeSlot.values) {
          final group = filtered.where((habit) => habit.timeSlot == slot).toList();
          if (group.isEmpty) {
            continue;
          }
          content.add(_GroupHeader(slot: slot, count: group.length));
          content.add(const SizedBox(height: 10));
          for (final habit in group) {
            content.add(
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ManageHabitCard(
                  habit: habit,
                  streak: controller.currentStreak(habit),
                  onEdit: () => openHabitForm(context, controller, habit: habit),
                  onDelete: () => deleteHabitFlow(context, controller, habit),
                ),
              ),
            );
          }
          content.add(const SizedBox(height: 4));
        }
      }

      content.add(const SizedBox(height: 8));
      content.add(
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
          title: const Text('كل العادات'),
          backgroundColor: scheme.surface,
          surfaceTintColor: Colors.transparent,
        ),
        if (allHabits.isNotEmpty)
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Row(
                children: <Widget>[
                  _FilterChip(
                    label: 'الكل',
                    selected: _filter == null,
                    onTap: () => _setFilter(null),
                  ),
                  const SizedBox(width: 8),
                  for (final slot in HabitTimeSlot.values) ...<Widget>[
                    _FilterChip(
                      label: slot.label,
                      selected: _filter == slot,
                      onTap: () => _setFilter(slot),
                    ),
                    if (slot != HabitTimeSlot.values.last) const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          sliver: SliverList(delegate: SliverChildListDelegate(content)),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: scheme.primary,
      backgroundColor: scheme.surfaceContainerLow,
      side: BorderSide(
        color: selected ? scheme.primary : scheme.outlineVariant.withValues(alpha: 0.6),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      labelStyle: theme.textTheme.labelMedium?.copyWith(
        color: selected ? scheme.onPrimary : scheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.slot, required this.count});

  final HabitTimeSlot slot;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: <Widget>[
        TonalIcon(
          icon: slot.icon,
          background: scheme.primaryContainer,
          foreground: scheme.onPrimaryContainer,
          size: 34,
          iconSize: 18,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            slot.label,
            style: theme.textTheme.titleMedium?.copyWith(color: scheme.onSurface),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            '$count',
            style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
