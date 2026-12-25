import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/photo_scene.dart';
import '../widgets/sheets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.state,
    required this.onCompose,
    required this.onExplore,
  });

  final AppState state;
  final VoidCallback onCompose;
  final ValueChanged<String> onExplore;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _tabIndex = 0;

  void _shareProfile() {
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('بطاقة ملفك جاهزة للمشاركة'),
          duration: Duration(milliseconds: 1500),
        ),
      );
  }

  void _openSettings() {
    HapticFeedback.selectionClick();
    showSettingsSheet(context, widget.state);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final state = widget.state;
    final me = state.me;
    final myPosts = state.myPosts;
    final saved = state.savedPosts;
    final showingSaved = _tabIndex == 1;
    final items = showingSaved ? saved : myPosts;
    final followingCount = state.creators
        .where((creator) => creator.id != 'me' && creator.isFollowing)
        .length;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 46),
                        child: Container(
                          height: 142,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF5B45E0),
                                Color(0xFFC93B20),
                                Color(0xFFFF8A5B),
                              ],
                              stops: [0, 0.62, 1],
                            ),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              const CustomPaint(
                                painter: LensCoverPainter(
                                  foreground: Colors.white,
                                ),
                              ),
                              PositionedDirectional(
                                top: 16,
                                start: 16,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xF5FFF8EE),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.auto_awesome_rounded,
                                        size: 15,
                                        color: Color(0xFF1B1520),
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        'مبدعة منذ ٢٠٢٤',
                                        style: textTheme.labelMedium?.copyWith(
                                          color: const Color(0xFF1B1520),
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        top: 138,
                        start: 24,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: palette.bg,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: palette.shadow.withValues(alpha: 0.14),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: GradientAvatar(
                            emoji: me.emoji,
                            paletteIndex: me.paletteIndex,
                            size: 92,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(me.name, style: textTheme.headlineMedium),
                            Icon(
                              Icons.verified_rounded,
                              size: 21,
                              color: palette.accent,
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          me.handle,
                          textDirection: TextDirection.ltr,
                          style: textTheme.bodySmall?.copyWith(
                            color: palette.muted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(me.bio, style: textTheme.bodyMedium),
                        const SizedBox(height: 16),
                        Material(
                          color: palette.surfaceAlt,
                          borderRadius: BorderRadius.circular(22),
                          clipBehavior: Clip.antiAlias,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _ProfileStat(
                                    value: arDigits(myPosts.length),
                                    label: 'منشور',
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 34,
                                  color: palette.outline,
                                ),
                                Expanded(
                                  child: _ProfileStat(
                                    value: compactCount(me.followers),
                                    label: 'متابع',
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 34,
                                  color: palette.outline,
                                ),
                                Expanded(
                                  child: _ProfileStat(
                                    value: arDigits(followingCount),
                                    label: 'أتابع',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              onPressed: _shareProfile,
                              icon: const Icon(
                                Icons.ios_share_rounded,
                                size: 19,
                              ),
                              label: const Text('مشاركة الملف'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _openSettings,
                              icon: const Icon(Icons.tune_rounded, size: 19),
                              label: const Text('الإعدادات'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: SelectablePill(
                      label: 'منشوراتي',
                      icon: Icons.grid_view_rounded,
                      selected: _tabIndex == 0,
                      expanded: true,
                      onTap: () => setState(() => _tabIndex = 0),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SelectablePill(
                      label: 'المحفوظات',
                      icon: Icons.bookmark_border_rounded,
                      selected: _tabIndex == 1,
                      expanded: true,
                      onTap: () => setState(() => _tabIndex = 1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: showingSaved
                  ? EmptyState(
                      emoji: '🔖',
                      title: 'لا محفوظات بعد',
                      message: 'احفظ اللحظات التي تعجبك لتجدها هنا بسرعة.',
                      actionLabel: 'استكشف الخلاصة',
                      actionIcon: Icons.explore_rounded,
                      onAction: () => widget.onExplore('لك'),
                    )
                  : EmptyState(
                      emoji: '📸',
                      title: 'لم تنشر بعد',
                      message:
                          'شارك أول لحظة لك، وستظهر هنا وفي خلاصة متابعيك.',
                      actionLabel: 'أنشئ أول منشور',
                      actionIcon: Icons.add_rounded,
                      onAction: widget.onCompose,
                    ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 100),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _ProfileTile(
                    post: items[index],
                    onTap: () => widget.onExplore(
                      showingSaved ? 'محفوظات' : 'لك',
                    ),
                  ),
                  childCount: items.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          textAlign: TextAlign.center,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: textTheme.labelSmall?.copyWith(color: context.palette.muted),
        ),
      ],
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({required this.post, required this.onTap});

  final FeedPost post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: 'فتح اللحظة: ${post.caption}',
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: palette.outline),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PhotoScene(
              emoji: post.emoji,
              paletteIndex: post.paletteIndex,
              emojiScale: 0.44,
              bottomScrim: true,
              showWatermark: false,
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onTap();
                },
                child: const SizedBox.expand(),
              ),
            ),
            if (post.kind == PostKind.reel)
              PositionedDirectional(
                top: 10,
                end: 10,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
              ),
            PositionedDirectional(
              start: 11,
              end: 11,
              bottom: 11,
              child: IgnorePointer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      post.caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                        shadows: const [
                          Shadow(color: Color(0x99000000), blurRadius: 8),
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.favorite_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            compactCount(post.likes),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              shadows: const [
                                Shadow(color: Color(0x99000000), blurRadius: 8),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
