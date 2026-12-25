import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/post_card.dart';
import '../widgets/sheets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.state,
    required this.scrollController,
    required this.onOpenProfile,
    required this.onOpenNotifications,
    required this.onCompose,
  });

  final AppState state;
  final ScrollController scrollController;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenNotifications;
  final VoidCallback onCompose;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _categories = ['لك', 'تصوير', 'قريب منك', 'محفوظات'];

  Future<void> _refresh() async {
    HapticFeedback.selectionClick();
    await widget.state.refreshFeed();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('الخلاصة محدثة حتى الآن'),
          duration: Duration(milliseconds: 1400),
        ),
      );
  }

  void _openCreator(String creatorId) {
    HapticFeedback.selectionClick();
    showCreatorSheet(context, widget.state, creatorId);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final state = widget.state;
    final feed = state.filteredFeed;
    final creators = state.spotlightCreators;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: _refresh,
        color: palette.primary,
        backgroundColor: palette.surface,
        displacement: 28,
        child: CustomScrollView(
          controller: widget.scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 12, 0),
                child: Row(
                  children: [
                    const LensMark(size: 38),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'LensFlow',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.ink,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'لحظاتك تستحق أن تُرى',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: palette.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Tooltip(
                      message: 'الإشعارات',
                      child: Semantics(
                        button: true,
                        label: state.unreadGroupCount > 0
                            ? 'الإشعارات، ${arDigits(state.unreadGroupCount)} مجموعات جديدة'
                            : 'الإشعارات',
                        child: IconButton(
                          key: const Key('home_notifications'),
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            widget.onOpenNotifications();
                          },
                          icon: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Icon(
                                state.unreadGroupCount > 0
                                    ? Icons.notifications_active_rounded
                                    : Icons.notifications_none_rounded,
                                size: 24,
                              ),
                              if (state.unreadGroupCount > 0)
                                PositionedDirectional(
                                  top: -5,
                                  end: -7,
                                  child: CountBadge(
                                    count: state.unreadGroupCount,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Tooltip(
                      message: 'ملفي الشخصي',
                      child: Material(
                        color: Colors.transparent,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            widget.onOpenProfile();
                          },
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: Center(
                              child: GradientAvatar(
                                emoji: state.me.emoji,
                                paletteIndex: state.me.paletteIndex,
                                size: 38,
                                ring: true,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مساء الضوء يا ليان',
                      style: textTheme.displayMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'لحظات مختارة من مبدعين تحبهم، ومساحة لأضوائك.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: palette.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 114,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
                  itemCount: creators.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 2),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _StoryItem(
                        emoji: state.me.emoji,
                        paletteIndex: state.me.paletteIndex,
                        label: 'قصتك',
                        highlight: false,
                        isAdd: true,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          widget.onCompose();
                        },
                      );
                    }
                    final creator = creators[index - 1];
                    return _StoryItem(
                      emoji: creator.emoji,
                      paletteIndex: creator.paletteIndex,
                      label: creator.name.split(' ').first,
                      highlight: creator.isFollowing,
                      onTap: () => _openCreator(creator.id),
                    );
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 0, 4),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: Row(
                    children: [
                      for (var i = 0; i < _categories.length; i++)
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            end: i == _categories.length - 1 ? 20 : 8,
                          ),
                          child: SelectablePill(
                            label: _categories[i],
                            selected: state.category == _categories[i],
                            onTap: () => state.setCategory(_categories[i]),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 18,
                      color: palette.accent,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        state.category == 'محفوظات'
                            ? 'محفوظاتك'
                            : state.category == 'تصوير'
                                ? 'لحظات تصوير'
                                : state.category == 'قريب منك'
                                    ? 'قريب منك'
                                    : 'لحظات اليوم',
                        style: textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${arDigits(feed.length)} لحظة',
                      style: textTheme.labelSmall?.copyWith(
                        color: palette.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (feed.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: state.category == 'محفوظات'
                    ? EmptyState(
                        emoji: '🔖',
                        title: 'لا محفوظات بعد',
                        message:
                            'اضغط على أيقونة الحفظ في أي منشور لتعود إليه لاحقاً.',
                        actionLabel: 'استكشف الخلاصة',
                        actionIcon: Icons.explore_rounded,
                        onAction: () {
                          HapticFeedback.selectionClick();
                          state.setCategory('لك');
                        },
                      )
                    : EmptyState(
                        emoji: '🎞️',
                        title: 'لا لحظات هنا بعد',
                        message:
                            'جرّب تصنيفاً آخر، أو انشر أول لحظة لك لتظهر هنا.',
                        actionLabel: 'أنشئ لحظة',
                        actionIcon: Icons.add_rounded,
                        onAction: widget.onCompose,
                      ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: PostCard(
                        state: state,
                        post: feed[index],
                      ),
                    ),
                    childCount: feed.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StoryItem extends StatelessWidget {
  const _StoryItem({
    required this.emoji,
    required this.paletteIndex,
    required this.label,
    required this.highlight,
    required this.onTap,
    this.isAdd = false,
  });

  final String emoji;
  final int paletteIndex;
  final String label;
  final bool highlight;
  final bool isAdd;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: isAdd ? 'أضف لحظة جديدة' : 'قصة $label',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 68,
                  height: 68,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      GradientAvatar(
                        emoji: emoji,
                        paletteIndex: paletteIndex,
                        size: 66,
                        ring: true,
                        ringHighlight: highlight,
                      ),
                      if (isAdd)
                        PositionedDirectional(
                          bottom: -2,
                          end: -2,
                          child: Container(
                            width: 25,
                            height: 25,
                            decoration: BoxDecoration(
                              color: palette.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: palette.bg,
                                width: 2.2,
                              ),
                            ),
                            child: Icon(
                              Icons.add_rounded,
                              size: 16,
                              color: palette.onPrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 5),
                SizedBox(
                  width: 74,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: textTheme.labelSmall?.copyWith(
                      color: palette.ink,
                      fontWeight: FontWeight.w700,
                    ),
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
