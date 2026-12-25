import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';
import 'home_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'reels_screen.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key, required this.state});

  final AppState state;

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  final ScrollController _homeScroll = ScrollController();
  final GlobalKey<ReelsScreenState> _reelsKey = GlobalKey<ReelsScreenState>();
  int _index = 0;

  @override
  void dispose() {
    _homeScroll.dispose();
    super.dispose();
  }

  void _scrollHomeToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_homeScroll.hasClients) return;
      if (context.reduceMotion) {
        _homeScroll.jumpTo(0);
      } else {
        _homeScroll.animateTo(
          0,
          duration: AppMotion.base,
          curve: AppMotion.enter,
        );
      }
    });
  }

  void _selectTab(int index) {
    HapticFeedback.selectionClick();
    if (index == _index) {
      if (index == 0) _scrollHomeToTop();
      return;
    }
    setState(() => _index = index);
  }

  Future<void> _openCompose() async {
    final state = widget.state;
    final kind = await showComposeSheet(context, state);
    if (!mounted || kind == null) return;
    state.setCategory('لك');
    setState(() => _index = kind == PostKind.reel ? 1 : 0);
    if (kind == PostKind.reel) {
      final newReel = state.reels.first;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reelsKey.currentState?.openPost(newReel.id);
      });
    } else {
      _scrollHomeToTop();
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            kind == PostKind.reel
                ? 'ريلزك جاهز للمشاهدة'
                : 'نُشرت لحظتك في الخلاصة',
          ),
          duration: const Duration(milliseconds: 1800),
        ),
      );
  }

  void _openCategory(String category) {
    widget.state.setCategory(category);
    setState(() => _index = 0);
    _scrollHomeToTop();
  }

  void _openTarget(String postId) {
    FeedPost? target;
    for (final post in widget.state.posts) {
      if (post.id == postId) {
        target = post;
        break;
      }
    }
    if (target == null) return;
    if (target.kind == PostKind.reel) {
      setState(() => _index = 1);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reelsKey.currentState?.openPost(postId);
      });
    } else {
      widget.state.setCategory('لك');
      setState(() => _index = 0);
      _scrollHomeToTop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final palette = context.palette;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final overlay =
        (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
            .copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: palette.bg,
      systemNavigationBarIconBrightness:
          dark ? Brightness.light : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: palette.bg,
        body: IndexedStack(
          index: _index,
          children: [
            HomeScreen(
              state: state,
              scrollController: _homeScroll,
              onOpenProfile: () => _selectTab(3),
              onOpenNotifications: () => _selectTab(2),
              onCompose: _openCompose,
            ),
            ReelsScreen(key: _reelsKey, state: state),
            NotificationsScreen(
              state: state,
              onOpenPost: _openTarget,
            ),
            ProfileScreen(
              state: state,
              onCompose: _openCompose,
              onExplore: _openCategory,
            ),
          ],
        ),
        bottomNavigationBar: _BottomDock(
          index: _index,
          unreadCount: state.unreadGroupCount,
          onSelect: _selectTab,
          onCompose: _openCompose,
        ),
      ),
    );
  }
}

class _BottomDock extends StatelessWidget {
  const _BottomDock({
    required this.index,
    required this.unreadCount,
    required this.onSelect,
    required this.onCompose,
  });

  final int index;
  final int unreadCount;
  final ValueChanged<int> onSelect;
  final VoidCallback onCompose;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return SizedBox(
      height: 90 + bottomInset,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 20,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                border: Border(
                  top: BorderSide(
                    color: palette.outline.withValues(alpha: 0.85),
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: palette.shadow.withValues(alpha: 0.09),
                    blurRadius: 26,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              padding: EdgeInsets.only(bottom: bottomInset),
              child: Row(
                children: [
                  Expanded(
                    child: _DockItem(
                      itemKey: const Key('nav_home'),
                      label: 'الرئيسية',
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home_rounded,
                      selected: index == 0,
                      onTap: () => onSelect(0),
                    ),
                  ),
                  Expanded(
                    child: _DockItem(
                      itemKey: const Key('nav_reels'),
                      label: 'ريلز',
                      icon: Icons.smart_display_outlined,
                      activeIcon: Icons.smart_display_rounded,
                      selected: index == 1,
                      onTap: () => onSelect(1),
                    ),
                  ),
                  const SizedBox(width: 86),
                  Expanded(
                    child: _DockItem(
                      itemKey: const Key('nav_notifications'),
                      label: 'إشعارات',
                      icon: Icons.notifications_none_rounded,
                      activeIcon: Icons.notifications_rounded,
                      selected: index == 2,
                      badgeCount: unreadCount,
                      onTap: () => onSelect(2),
                    ),
                  ),
                  Expanded(
                    child: _DockItem(
                      itemKey: const Key('nav_profile'),
                      label: 'ملفي',
                      icon: Icons.person_outline_rounded,
                      activeIcon: Icons.person_rounded,
                      selected: index == 3,
                      onTap: () => onSelect(3),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            child: _ComposeFab(onTap: onCompose),
          ),
        ],
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({
    required this.itemKey,
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final Key itemKey;
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: itemKey,
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 5),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 28,
                    decoration: BoxDecoration(
                      color:
                          selected ? palette.primarySoft : Colors.transparent,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          selected ? activeIcon : icon,
                          size: 23,
                          color: selected ? palette.primary : palette.muted,
                        ),
                        if (badgeCount > 0)
                          PositionedDirectional(
                            top: -6,
                            end: -9,
                            child: CountBadge(count: badgeCount),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 3),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: textTheme.labelSmall?.copyWith(
                        color: selected ? palette.primary : palette.muted,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w600,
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

class _ComposeFab extends StatelessWidget {
  const _ComposeFab({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: 'أنشئ لحظة جديدة',
      child: Tooltip(
        message: 'أنشئ لحظة جديدة',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: const Key('compose_fab'),
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            customBorder: const StadiumBorder(),
            child: Ink(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    Color(0xFFC93B20),
                    Color(0xFF9B356F),
                    Color(0xFF5B45E0),
                  ],
                ),
                borderRadius: BorderRadius.circular(99),
                boxShadow: [
                  BoxShadow(
                    color: palette.primary.withValues(alpha: 0.34),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 58, minWidth: 96),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'أنشئ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                          shadows: const [
                            Shadow(color: Color(0x55000000), blurRadius: 6),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
