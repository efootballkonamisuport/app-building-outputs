import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_controller.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final HabitController controller;

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final scheme = theme.colorScheme;
        return AlertDialog(
          backgroundColor: scheme.surfaceContainerHigh,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          icon: TonalIcon(
            icon: Icons.restart_alt_rounded,
            background: scheme.errorContainer,
            foreground: scheme.onErrorContainer,
            size: 56,
            iconSize: 28,
          ),
          title: Text(
            'إعادة تعيين البيانات؟',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(color: scheme.onSurface),
          ),
          content: Text(
            'سيتم استبدال عاداتك الحالية وسجل إنجازاتك بالبيانات التجريبية. لا يمكن التراجع عن هذا الإجراء.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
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
              child: const Text('إعادة التعيين'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }
    if (controller.hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
    await controller.resetHabitData();
    if (!context.mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(content: Text('تمت إعادة تعيين البيانات')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return CustomScrollView(
      primary: false,
      slivers: <Widget>[
        SliverAppBar.large(
          pinned: true,
          title: const Text('الإعدادات'),
          backgroundColor: scheme.surface,
          surfaceTintColor: Colors.transparent,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              const _OfflineCard(),
              const SizedBox(height: 26),
              const _SettingsLabel('المظهر'),
              const SizedBox(height: 10),
              _ThemeSelector(controller: controller),
              const SizedBox(height: 24),
              const _SettingsLabel('التجربة'),
              const SizedBox(height: 10),
              Material(
                color: scheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: scheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  secondary: TonalIcon(
                    icon: Icons.vibration_rounded,
                    background: scheme.primaryContainer,
                    foreground: scheme.onPrimaryContainer,
                    size: 40,
                    iconSize: 21,
                  ),
                  title: Text(
                    'الاهتزاز عند الإنجاز',
                    style: theme.textTheme.titleSmall?.copyWith(color: scheme.onSurface),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      'لمسة خفيفة تؤكد تسجيل العادة.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  value: controller.hapticsEnabled,
                  onChanged: (value) async {
                    if (value) {
                      HapticFeedback.selectionClick();
                    }
                    await controller.setHapticsEnabled(value);
                  },
                ),
              ),
              const SizedBox(height: 24),
              const _SettingsLabel('البيانات'),
              const SizedBox(height: 10),
              Material(
                color: scheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: scheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  leading: TonalIcon(
                    icon: Icons.restart_alt_rounded,
                    background: scheme.errorContainer,
                    foreground: scheme.onErrorContainer,
                    size: 40,
                    iconSize: 22,
                  ),
                  title: Text(
                    'إعادة تعيين البيانات',
                    style: theme.textTheme.titleSmall?.copyWith(color: scheme.onSurface),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      'استعادة العادات التجريبية وحذف سجلك الحالي.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  onTap: () => _confirmReset(context),
                ),
              ),
              const SizedBox(height: 28),
              Column(
                children: <Widget>[
                  Text(
                    'Habit Tracker',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'الإصدار 1.0.0',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _OfflineCard extends StatelessWidget {
  const _OfflineCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TonalIcon(
            icon: Icons.cloud_off_rounded,
            background: scheme.primary,
            foreground: scheme.onPrimary,
            size: 46,
            iconSize: 24,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'يعمل دون إنترنت',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'عاداتك وسجلك محفوظان على جهازك فقط، وتعود إليها في أي وقت.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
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

class _SettingsLabel extends StatelessWidget {
  const _SettingsLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector({required this.controller});

  final HabitController controller;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: _ThemeOption(
              controller: controller,
              mode: ThemeMode.system,
              label: 'النظام',
              icon: Icons.brightness_auto_rounded,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ThemeOption(
              controller: controller,
              mode: ThemeMode.light,
              label: 'فاتح',
              icon: Icons.light_mode_rounded,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ThemeOption(
              controller: controller,
              mode: ThemeMode.dark,
              label: 'داكن',
              icon: Icons.dark_mode_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.controller,
    required this.mode,
    required this.label,
    required this.icon,
  });

  final HabitController controller;
  final ThemeMode mode;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = controller.themeMode == mode;
    return Semantics(
      button: true,
      selected: selected,
      label: 'المظهر: $label',
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: selected
                ? scheme.primary
                : scheme.outlineVariant.withValues(alpha: 0.5),
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            if (controller.hapticsEnabled) {
              HapticFeedback.selectionClick();
            }
            controller.setThemeMode(mode);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  icon,
                  size: 26,
                  color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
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
