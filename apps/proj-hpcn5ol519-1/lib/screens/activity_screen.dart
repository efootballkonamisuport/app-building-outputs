import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key, required this.state});

  final AppState state;

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  ActivityKind? _filter;

  String _dayLabel(DateTime time) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(time.year, time.month, time.day);
    final difference = today.difference(day).inDays;
    if (difference <= 0) return 'اليوم';
    if (difference == 1) return 'أمس';
    if (difference <= 7) return 'هذا الأسبوع';
    return 'سابقًا';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final all = widget.state.activity;
    final filtered = _filter == null
        ? all
        : all.where((entry) => entry.kind == _filter).toList();

    final filters = <_FilterSpec>[
      _FilterSpec(label: 'الكل', kind: null, icon: Icons.history_rounded),
      _FilterSpec(
        label: 'الموافقات',
        kind: ActivityKind.consent,
        icon: ActivityKind.consent.icon,
      ),
      _FilterSpec(
        label: 'الملفات',
        kind: ActivityKind.file,
        icon: ActivityKind.file.icon,
      ),
      _FilterSpec(
        label: 'الأمان',
        kind: ActivityKind.security,
        icon: ActivityKind.security.icon,
      ),
    ];

    int countFor(ActivityKind? kind) {
      if (kind == null) return all.length;
      return all.where((entry) => entry.kind == kind).length;
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        const ScreenHeader(
          title: 'السجل',
          subtitle: 'كل موافقة أو إنهاء جلسة أو نقل ملف محفوظ هنا بوضوح.',
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              for (var i = 0; i < filters.length; i++) ...[
                _FilterChip(
                  spec: filters[i],
                  count: countFor(filters[i].kind),
                  selected: _filter == filters[i].kind,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _filter = filters[i].kind);
                  },
                ),
                if (i != filters.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (filtered.isEmpty)
          const EmptyState(
            icon: Icons.history_toggle_off_rounded,
            title: 'لا أحداث في هذا التصنيف',
            message:
                'جرّب تصنيفًا آخر لعرض الموافقات أو الملفات أو الأحداث الأمنية.',
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                for (var i = 0; i < filtered.length; i++)
                  _ActivityRow(
                    entry: filtered[i],
                    dayLabel: _dayLabel(filtered[i].time),
                    isLast: i == filtered.length - 1,
                  ),
              ],
            ),
          ),
        if (filtered.isNotEmpty) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'يبقى السجل على هذا الجهاز، وتظهر فيه الموافقات التي منحتها أو رفضتها فقط.',
                    style: context.texts.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _FilterSpec {
  const _FilterSpec({
    required this.label,
    required this.kind,
    required this.icon,
  });

  final String label;
  final ActivityKind? kind;
  final IconData icon;
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.spec,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final _FilterSpec spec;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final foreground = selected ? scheme.onPrimary : scheme.onSurface;
    final countBg = selected
        ? scheme.onPrimary.withValues(alpha: 0.20)
        : scheme.surfaceContainerHigh;
    final countFg = selected ? scheme.onPrimary : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: '${spec.label}، $count',
      child: Material(
        color: selected ? scheme.primary : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(spec.icon, size: 17, color: foreground),
                  const SizedBox(width: 6),
                  Text(
                    spec.label,
                    style: context.texts.labelLarge?.copyWith(color: foreground),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: countBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$count',
                      style: context.texts.labelSmall?.copyWith(
                        color: countFg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.entry,
    required this.dayLabel,
    required this.isLast,
  });

  final ActivityEntry entry;
  final String dayLabel;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 44,
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: entry.kind.background(context),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    entry.kind.icon,
                    size: 22,
                    color: entry.kind.foreground(context),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Center(
                      child: Container(
                        width: 2,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: scheme.outlineVariant,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 8 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$dayLabel · ${entry.kind.filterLabel}',
                    style: context.texts.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          entry.title,
                          style: context.texts.titleMedium,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          formatTimeLabel(entry.time),
                          style: context.texts.labelSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.detail,
                    style: context.texts.bodySmall?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
