import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

class GuidanceScreen extends StatefulWidget {
  const GuidanceScreen({
    super.key,
    required this.onOpenJournal,
    required this.onOpenSerenity,
  });

  final VoidCallback onOpenJournal;
  final VoidCallback onOpenSerenity;

  @override
  State<GuidanceScreen> createState() => _GuidanceScreenState();
}

class _GuidanceScreenState extends State<GuidanceScreen> {
  String _selectedId = 'let_down';

  GuidanceCase get _selected {
    return guidanceCases.firstWhere((item) => item.id == _selectedId);
  }

  void _selectGuidance(String id) {
    if (id == _selectedId) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _selectedId = id;
    });
  }

  void _saveGuidance(ReflectionState state, GuidanceCase item) {
    final added = state.saveGuidance(item);
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 6),
        content: Text(
          added
              ? 'أُضيف الإرشاد إلى يومياتك.'
              : 'هذا الإرشاد محفوظ في يومياتك.',
        ),
        action: SnackBarAction(label: 'عرض', onPressed: widget.onOpenJournal),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = context.scheme;
    final texts = context.texts;
    final selected = _selected;
    final isSaved = state.isGuidanceSaved(selected.id);

    return CustomScrollView(
      key: const PageStorageKey<String>('guidance-scroll'),
      slivers: [
        const SliverAppBar.medium(
          automaticallyImplyLeading: false,
          title: Text('بوصلة الناس'),
        ),
        SliverPadding(
          padding: const EdgeInsets.only(bottom: 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'لكل معاملة درس',
                      style: texts.headlineSmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'اختر الأقرب لما مررت به، وخذ ما يخفف عنك. لا تردّ وأنت في قمة الألم.',
                      style: texts.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                clipBehavior: Clip.none,
                child: Row(
                  children: [
                    for (final item in guidanceCases)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: _TreatmentChip(
                          item: item,
                          selected: item.id == selected.id,
                          onSelected: () => _selectGuidance(item.id),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      alignment: AlignmentDirectional.topStart,
                      children: [
                        ...previousChildren,
                        if (currentChild != null) currentChild,
                      ],
                    );
                  },
                  transitionBuilder: (child, animation) {
                    final slide = Tween<Offset>(
                      begin: const Offset(0, 0.018),
                      end: Offset.zero,
                    ).animate(animation);
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(position: slide, child: child),
                    );
                  },
                  child: _GuidanceCard(
                    key: ValueKey<String>(selected.id),
                    item: selected,
                    saved: isSaved,
                    onSave: () => _saveGuidance(state, selected),
                    onOpenJournal: widget.onOpenJournal,
                    onOpenSerenity: widget.onOpenSerenity,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'هذه البوصلة مرآة لا حكم. خذ ما يناسبك واترك ما لا يشبهك.',
                  textAlign: TextAlign.center,
                  style: texts.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _TreatmentChip extends StatelessWidget {
  const _TreatmentChip({
    required this.item,
    required this.selected,
    required this.onSelected,
  });

  final GuidanceCase item;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final texts = context.texts;
    final tone = context.guidanceColors(item.tone);
    return ChoiceChip(
      selected: selected,
      showCheckmark: true,
      onSelected: (_) => onSelected(),
      avatar: selected
          ? null
          : Icon(item.icon, size: 18, color: scheme.onSurfaceVariant),
      selectedColor: tone.container,
      backgroundColor: scheme.surfaceContainerLow,
      checkmarkColor: tone.onContainer,
      side: BorderSide(
        color: selected
            ? tone.accent.withValues(alpha: 0.45)
            : scheme.outlineVariant,
      ),
      label: Text(item.choiceLabel),
      labelStyle: texts.labelLarge?.copyWith(
        color: selected ? tone.onContainer : scheme.onSurface,
        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}

class _GuidanceCard extends StatelessWidget {
  const _GuidanceCard({
    super.key,
    required this.item,
    required this.saved,
    required this.onSave,
    required this.onOpenJournal,
    required this.onOpenSerenity,
  });

  final GuidanceCase item;
  final bool saved;
  final VoidCallback onSave;
  final VoidCallback onOpenJournal;
  final VoidCallback onOpenSerenity;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final texts = context.texts;
    final tone = context.guidanceColors(item.tone);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: tone.container,
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(item.icon, color: tone.onContainer, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: texts.headlineSmall?.copyWith(
                          color: tone.onContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.subtitle,
                        style: texts.bodyMedium?.copyWith(
                          color: tone.onContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.self_improvement_rounded,
                      size: 22,
                      color: tone.accent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'تأمل هادئ',
                        style: texts.titleSmall?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  item.reframe,
                  style: texts.titleMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Icon(Icons.checklist_rounded, size: 22, color: tone.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'خطوات عملية',
                        style: texts.titleSmall?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (var index = 0; index < item.steps.length; index++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: index == item.steps.length - 1 ? 0 : 12,
                    ),
                    child: _StepRow(
                      number: index + 1,
                      text: item.steps[index],
                      tone: tone,
                    ),
                  ),
                const SizedBox(height: 22),
                _KeepBox(
                  icon: Icons.favorite_rounded,
                  label: 'ما يستحق أن يبقى',
                  text: item.keep,
                  container: tone.container,
                  onContainer: tone.onContainer,
                ),
                const SizedBox(height: 10),
                _KeepBox(
                  icon: Icons.layers_clear_rounded,
                  label: 'ما لا يستحق أن تحمله',
                  text: item.release,
                  container: scheme.surfaceContainerHighest,
                  onContainer: scheme.onSurface,
                ),
                const SizedBox(height: 22),
                if (!saved)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onSave,
                      icon: const Icon(Icons.bookmark_add_rounded),
                      label: const Text('احفظ في يومياتي'),
                    ),
                  )
                else
                  Tooltip(
                    message: 'عرض الخاطرة في يومياتي',
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: onOpenJournal,
                        icon: const Icon(Icons.check_circle_rounded),
                        label: const Text('محفوظ في يومياتي'),
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                Center(
                  child: TextButton.icon(
                    onPressed: onOpenSerenity,
                    icon: const Icon(Icons.air_rounded),
                    label: const Text('خذ نفساً قبل أن ترد'),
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

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.text,
    required this.tone,
  });

  final int number;
  final String text;
  final ToneColors tone;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final texts = context.texts;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tone.container,
            shape: BoxShape.circle,
          ),
          child: Text(
            toArabicDigits(number),
            style: texts.labelLarge?.copyWith(
              color: tone.onContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              text,
              style: texts.bodyMedium?.copyWith(
                color: scheme.onSurface,
                height: 1.65,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _KeepBox extends StatelessWidget {
  const _KeepBox({
    required this.icon,
    required this.label,
    required this.text,
    required this.container,
    required this.onContainer,
  });

  final IconData icon;
  final String label;
  final String text;
  final Color container;
  final Color onContainer;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: container,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 20, color: onContainer),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: texts.labelMedium?.copyWith(
                    color: onContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: texts.bodyMedium?.copyWith(
                    color: onContainer,
                    height: 1.6,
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
