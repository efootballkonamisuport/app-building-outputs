import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/activity_screen.dart';
import 'screens/devices_screen.dart';
import 'screens/file_picker_sheet.dart';
import 'screens/files_screen.dart';
import 'screens/privacy_screen.dart';
import 'screens/session_screen.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets.dart';

void main() {
  runApp(const RtxApp());
}

class RtxApp extends StatefulWidget {
  const RtxApp({super.key});

  @override
  State<RtxApp> createState() => _RtxAppState();
}

class _RtxAppState extends State<RtxApp> {
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    _state = AppState();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  ThemeMode _themeMode(AppThemePreference preference) {
    switch (preference) {
      case AppThemePreference.system:
        return ThemeMode.system;
      case AppThemePreference.light:
        return ThemeMode.light;
      case AppThemePreference.dark:
        return ThemeMode.dark;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppThemePreference>(
      valueListenable: _state.themePreference,
      builder: (context, preference, _) {
        return MaterialApp(
          title: 'RTX',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _themeMode(preference),
          builder: (context, child) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: HomeShell(state: _state),
        );
      },
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.tab,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final AppTab tab;
  final String label;
  final IconData icon;
  final IconData activeIcon;
}

const _navItems = <_NavItem>[
  _NavItem(
    tab: AppTab.devices,
    label: 'الأجهزة',
    icon: Icons.devices_outlined,
    activeIcon: Icons.devices_rounded,
  ),
  _NavItem(
    tab: AppTab.files,
    label: 'الملفات',
    icon: Icons.folder_outlined,
    activeIcon: Icons.folder_rounded,
  ),
  _NavItem(
    tab: AppTab.activity,
    label: 'السجل',
    icon: Icons.receipt_long_outlined,
    activeIcon: Icons.receipt_long_rounded,
  ),
  _NavItem(
    tab: AppTab.privacy,
    label: 'الخصوصية',
    icon: Icons.shield_outlined,
    activeIcon: Icons.shield_rounded,
  ),
];

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.state});

  final AppState state;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  AppTab _tab = AppTab.devices;

  AppState get state => widget.state;

  void _selectTab(AppTab tab) {
    if (_tab == tab) return;
    HapticFeedback.selectionClick();
    setState(() => _tab = tab);
  }

  Future<void> _openSession() async {
    HapticFeedback.lightImpact();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SessionScreen(
          state: state,
          onOpenFiles: () {
            if (mounted) setState(() => _tab = AppTab.files);
          },
        ),
      ),
    );
  }

  Future<void> _openPairing() async {
    final device = await showModalBottomSheet<RemoteDevice>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => PairingSheet(state: state),
    );
    if (device == null || !mounted) return;
    final request = state.createRequestFor(device.id);
    if (request == null) {
      showRtxSnack(
        context,
        'هذا الجهاز مرتبط بجلسة نشطة بالفعل.',
        icon: Icons.info_outline_rounded,
      );
      return;
    }
    await openConsentReview(
      context,
      state: state,
      request: request,
      onOpenSession: _openSession,
    );
  }

  Future<void> _sendFile() async {
    final file = await showDemoFilePicker(context);
    if (file == null || !mounted) return;
    final started = state.sendFile(file);
    if (!started) {
      showRtxSnack(
        context,
        'نقل الملفات غير متاح في هذه الجلسة.',
        icon: Icons.info_outline_rounded,
      );
      return;
    }
    HapticFeedback.lightImpact();
    showRtxSnack(
      context,
      'بدأ إرسال ${file.name}',
      icon: Icons.upload_file_rounded,
    );
  }

  Widget _fullWidthButton({
    required VoidCallback onPressed,
    required IconData icon,
    required String label,
  }) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label),
      ),
    );
  }

  Widget? _buildActionBar(BuildContext context) {
    switch (_tab) {
      case AppTab.devices:
        final active = state.session != null;
        return _PrimaryActionBar(
          button: _fullWidthButton(
            onPressed: active ? _openSession : _openPairing,
            icon: active ? Icons.sensors_rounded : Icons.add_link_rounded,
            label: active ? 'فتح الجلسة النشطة' : 'ربط جهاز جديد',
          ),
        );
      case AppTab.files:
        if (state.canTransferFiles) {
          return _PrimaryActionBar(
            button: _fullWidthButton(
              onPressed: _sendFile,
              icon: Icons.upload_file_rounded,
              label: 'إرسال ملف',
            ),
          );
        }
        if (state.session == null) {
          return _PrimaryActionBar(
            helper: 'ابدأ جلسة بموافقتك لتتمكن من إرسال الملفات.',
            button: _fullWidthButton(
              onPressed: () => _selectTab(AppTab.devices),
              icon: Icons.add_link_rounded,
              label: 'بدء جلسة',
            ),
          );
        }
        if (!state.allowFileTransfers) {
          return _PrimaryActionBar(
            helper: 'نقل الملفات معطّل من إعدادات الخصوصية.',
            button: _fullWidthButton(
              onPressed: () => _selectTab(AppTab.privacy),
              icon: Icons.tune_rounded,
              label: 'مراجعة إعدادات النقل',
            ),
          );
        }
        return _PrimaryActionBar(
          helper: 'نقل الملفات غير مشمول في الجلسة الحالية.',
          button: _fullWidthButton(
            onPressed: _openSession,
            icon: Icons.tune_rounded,
            label: 'مراجعة صلاحيات الجلسة',
          ),
        );
      case AppTab.activity:
      case AppTab.privacy:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final actionBar = _buildActionBar(context);
        final wide = MediaQuery.sizeOf(context).width >= 980;
        final content = IndexedStack(
          index: _tab.index,
          children: [
            DevicesScreen(
              state: state,
              onOpenSession: _openSession,
              onOpenPrivacy: () => _selectTab(AppTab.privacy),
            ),
            FilesScreen(
              state: state,
              onOpenSession: _openSession,
            ),
            ActivityScreen(state: state),
            PrivacyScreen(state: state),
          ],
        );

        if (wide) {
          return Scaffold(
            body: SafeArea(
              bottom: actionBar == null,
              child: Row(
                children: [
                  _SideRail(selected: _tab, onSelect: _selectTab),
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: context.scheme.outlineVariant,
                  ),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 980),
                        child: content,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: actionBar == null
                ? null
                : SafeArea(top: false, child: actionBar),
          );
        }

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: content,
              ),
            ),
          ),
          bottomNavigationBar: _BottomDock(
            selected: _tab,
            onSelect: _selectTab,
            actionBar: actionBar,
          ),
        );
      },
    );
  }
}

class _BottomDock extends StatelessWidget {
  const _BottomDock({
    required this.selected,
    required this.onSelect,
    required this.actionBar,
  });

  final AppTab selected;
  final ValueChanged<AppTab> onSelect;
  final Widget? actionBar;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (actionBar != null) actionBar!,
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: _TactileBar(selected: selected, onSelect: onSelect),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TactileBar extends StatelessWidget {
  const _TactileBar({required this.selected, required this.onSelect});

  final AppTab selected;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: scheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.32 : 0.09),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        children: [
          for (final item in _navItems)
            Expanded(
              child: _BottomNavItem(
                item: item,
                selected: selected == item.tab,
                onTap: () => onSelect(item.tab),
              ),
            ),
        ],
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final foreground = selected
        ? scheme.onPrimaryContainer
        : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: context.motionMedium,
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
            decoration: BoxDecoration(
              color: selected ? scheme.primaryContainer : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: selected ? 1 : 0.94,
                  duration: context.motionMedium,
                  curve: Curves.easeOutBack,
                  child: Icon(
                    selected ? item.activeIcon : item.icon,
                    size: 24,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.labelSmall?.copyWith(
                    color: foreground,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedContainer(
                  duration: context.motionMedium,
                  curve: Curves.easeOutCubic,
                  width: selected ? 14 : 4,
                  height: 3,
                  decoration: BoxDecoration(
                    color: selected ? scheme.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(2),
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

class _SideRail extends StatelessWidget {
  const _SideRail({required this.selected, required this.onSelect});

  final AppTab selected;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Container(
      width: 108,
      color: scheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
      child: Column(
        children: [
          const _RailBrand(),
          const SizedBox(height: 24),
          for (final item in _navItems) ...[
            _SideRailItem(
              item: item,
              selected: selected == item.tab,
              onTap: () => onSelect(item.tab),
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

class _RailBrand extends StatelessWidget {
  const _RailBrand();

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 27,
                height: 27,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: scheme.onPrimary.withValues(alpha: 0.28),
                    width: 1.4,
                  ),
                ),
              ),
              Icon(Icons.sensors_rounded, color: scheme.onPrimary, size: 24),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'RTX',
          style: context.texts.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
      ],
    );
  }
}

class _SideRailItem extends StatelessWidget {
  const _SideRailItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final foreground = selected
        ? scheme.onPrimaryContainer
        : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: context.motionMedium,
            curve: Curves.easeOutCubic,
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 70),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? scheme.primaryContainer : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: selected ? 1 : 0.94,
                  duration: context.motionMedium,
                  curve: Curves.easeOutBack,
                  child: Icon(
                    selected ? item.activeIcon : item.icon,
                    size: 25,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  item.label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.labelSmall?.copyWith(
                    color: foreground,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                AnimatedContainer(
                  duration: context.motionMedium,
                  width: selected ? 16 : 4,
                  height: 3,
                  decoration: BoxDecoration(
                    color: selected ? scheme.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(2),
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

class _PrimaryActionBar extends StatelessWidget {
  const _PrimaryActionBar({required this.button, this.helper});

  final Widget button;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (helper != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    helper!,
                    textAlign: TextAlign.center,
                    style: context.texts.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              button,
            ],
          ),
        ),
      ),
    );
  }
}
