import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key, required this.state});

  final AppState state;

  Future<void> _resetDemo(BuildContext context) async {
    final confirmed = await showRtxConfirmDialog(
      context,
      title: 'إعادة ضبط البيانات؟',
      message:
          'ستعود الأجهزة والطلبات والسجل إلى البداية، وستنتهي أي جلسة نشطة أو عملية نقل جارية.',
      confirmLabel: 'إعادة الضبط',
      destructive: true,
      icon: Icons.restart_alt_rounded,
    );
    if (!confirmed || !context.mounted) return;
    HapticFeedback.mediumImpact();
    state.resetDemo();
    showRtxSnack(
      context,
      'أُعيد ضبط البيانات التجريبية.',
      icon: Icons.restart_alt_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final allowFiles = state.allowFileTransfers;

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        const ScreenHeader(
          title: 'الخصوصية والتحكم',
          subtitle: 'قواعد واضحة تحمي جهازك في كل جلسة.',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Panel(
            radius: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: scheme.tertiaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.palette_outlined,
                        size: 21,
                        color: scheme.onTertiaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('المظهر', style: context.texts.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            'اختر ما يناسبك. يتبع النظام إعداد جهازك.',
                            style: context.texts.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ValueListenableBuilder<AppThemePreference>(
                  valueListenable: state.themePreference,
                  builder: (context, preference, _) {
                    return Row(
                      children: [
                        for (final option in AppThemePreference.values) ...[
                          Expanded(
                            child: _ThemeChoice(
                              option: option,
                              selected: preference == option,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                state.setThemePreference(option);
                              },
                            ),
                          ),
                          if (option != AppThemePreference.values.last)
                            const SizedBox(width: 8),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: SectionTitle(title: 'قواعد الجلسة'),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Panel(
            padding: EdgeInsets.zero,
            radius: 22,
            child: Column(
              children: [
                const _RuleRow(
                  icon: Icons.verified_user_outlined,
                  title: 'الموافقة الصريحة',
                  subtitle: 'مطلوبة دائمًا قبل بدء أي تحكم، ولا يمكن تعطيلها.',
                  trailing: Pill(
                    label: 'ثابت',
                    icon: Icons.lock_outline_rounded,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: Divider(height: 1),
                ),
                _RuleToggleRow(
                  icon: Icons.swap_vert_rounded,
                  title: 'السماح بنقل الملفات',
                  subtitle: allowFiles
                      ? 'يمكنك إرسال الملفات أثناء الجلسة وفق الصلاحيات.'
                      : 'إرسال الملفات متوقف، وأي نقل جارٍ يُلغى فورًا.',
                  value: allowFiles,
                  onChanged: (value) {
                    HapticFeedback.selectionClick();
                    state.setAllowFileTransfers(value);
                    showRtxSnack(
                      context,
                      value
                          ? 'يمكنك الآن إرسال الملفات ضمن الجلسات الموافَق عليها.'
                          : 'تم إيقاف نقل الملفات وإلغاء أي عمليات جارية.',
                      icon: value
                          ? Icons.check_circle_outline_rounded
                          : Icons.lock_outline_rounded,
                    );
                  },
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: Divider(height: 1),
                ),
                _RuleRow(
                  icon: Icons.stop_circle_outlined,
                  title: 'سحب الصلاحيات فورًا',
                  subtitle: 'سحب آخر صلاحية ينهي الجلسة تلقائيًا.',
                  trailing: Pill(
                    label: 'مفعّل',
                    icon: Icons.check_rounded,
                    foreground: context.status.success,
                    background: context.status.successContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: SectionTitle(title: 'كيف تحمي جلستك؟'),
        ),
        const SizedBox(height: 12),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Panel(
            padding: EdgeInsets.zero,
            radius: 22,
            child: Column(
              children: [
                _StepRow(
                  number: '1',
                  icon: Icons.notifications_active_outlined,
                  title: 'تصل الطلبات أولًا',
                  text: 'لا يبدأ التحكم تلقائيًا. كل طلب ينتظر مراجعتك.',
                ),
                _StepDivider(),
                _StepRow(
                  number: '2',
                  icon: Icons.fact_check_outlined,
                  title: 'أنت تختار كل صلاحية',
                  text: 'عرض الشاشة، التحكم باللمس، أو نقل الملفات. لا شيء يُختار عنك.',
                ),
                _StepDivider(),
                _StepRow(
                  number: '3',
                  icon: Icons.pan_tool_alt_outlined,
                  title: 'تسحب الثقة في أي لحظة',
                  text: 'أوقف أي صلاحية فورًا، وسحب آخر صلاحية ينهي الجلسة.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: SectionTitle(title: 'بيانات النسخة التجريبية'),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Panel(
            radius: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'يعمل هذا الإصدار محليًا بالكامل. الطلبات ونقل الملفات محاكاة داخل التطبيق، ولا يوجد اتصال شبكي أو إرسال لبياناتك.',
                        style: context.texts.bodySmall?.copyWith(height: 1.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _resetDemo(context),
                    icon: const Icon(Icons.restart_alt_rounded, size: 19),
                    label: const Text('إعادة ضبط البيانات التجريبية'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.shield_outlined,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'الخصوصية ليست خيارًا إضافيًا في RTX، بل شرط لبدء أي جلسة.',
                  style: context.texts.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final AppThemePreference option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final foreground = selected ? scheme.onPrimaryContainer : scheme.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      label: 'مظهر ${option.label}',
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 76),
            child: Stack(
              children: [
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 10,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(option.icon, size: 22, color: foreground),
                        const SizedBox(height: 5),
                        Text(
                          option.label,
                          textAlign: TextAlign.center,
                          style: context.texts.labelMedium?.copyWith(
                            color: foreground,
                            fontWeight: selected
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (selected)
                  PositionedDirectional(
                    top: 6,
                    end: 6,
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: scheme.primary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 22, color: scheme.onSurface),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.texts.titleSmall),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: context.texts.bodySmall?.copyWith(height: 1.45),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: trailing,
          ),
        ],
      ),
    );
  }
}

class _RuleToggleRow extends StatelessWidget {
  const _RuleToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 22, color: scheme.onSurface),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(title, style: context.texts.titleSmall),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: context.texts.bodySmall?.copyWith(height: 1.45),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.icon,
    required this.title,
    required this.text,
  });

  final String number;
  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: context.texts.titleSmall?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(title, style: context.texts.titleSmall),
                    ),
                    const SizedBox(width: 6),
                    Icon(icon, size: 18, color: scheme.onSurfaceVariant),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  text,
                  style: context.texts.bodySmall?.copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepDivider extends StatelessWidget {
  const _StepDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 14),
      child: Divider(height: 1),
    );
  }
}
