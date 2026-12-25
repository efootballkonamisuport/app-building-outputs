import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/like_button.dart';
import '../widgets/photo_scene.dart';
import '../widgets/sheets.dart';

class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key, required this.state});

  final AppState state;

  @override
  State<ReelsScreen> createState() => ReelsScreenState();
}

class ReelsScreenState extends State<ReelsScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Jumps to the reel that belongs to [postId]. Used when a grouped
  /// notification points at a reel or right after publishing one.
  void openPost(String postId) {
    final reels = widget.state.reels;
    final target = reels.indexWhere((reel) => reel.id == postId);
    if (target < 0 || !_controller.hasClients) return;
    if (context.reduceMotion) {
      _controller.jumpToPage(target);
    } else {
      _controller.animateToPage(
        target,
        duration: AppMotion.slow,
        curve: AppMotion.enter,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final reels = state.reels;
    final reduce = context.reduceMotion;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: ColoredBox(
        color: Colors.black,
        child: reels.isEmpty
            ? const Center(
                child: Text(
                  'لا توجد ريلز بعد',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    controller: _controller,
                    scrollDirection: Axis.vertical,
                    physics: const BouncingScrollPhysics(),
                    itemCount: reels.length,
                    onPageChanged: (value) {
                      HapticFeedback.selectionClick();
                      setState(() => _index = value);
                    },
                    itemBuilder: (context, index) => _ReelPage(
                      state: state,
                      reel: reels[index],
                    ),
                  ),
                  PositionedDirectional(
                    top: 0,
                    start: 0,
                    end: 0,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.36),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.24),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.play_circle_fill_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'ريلز',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.36),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.24),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var i = 0; i < reels.length; i++)
                                    AnimatedContainer(
                                      duration: reduce
                                          ? const Duration(milliseconds: 1)
                                          : AppMotion.fast,
                                      curve: AppMotion.enter,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 2.5,
                                      ),
                                      width: i == _index ? 18 : 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: i == _index
                                            ? Colors.white
                                            : Colors.white
                                                .withValues(alpha: 0.42),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _ReelPage extends StatelessWidget {
  const _ReelPage({required this.state, required this.reel});

  final AppState state;
  final FeedPost reel;

  void _openComments(BuildContext context) {
    HapticFeedback.selectionClick();
    showCommentsSheet(context, state, reel.id);
  }

  void _toggleSave(BuildContext context) {
    HapticFeedback.selectionClick();
    state.toggleSave(reel.id);
    final message =
        reel.saved ? 'أُضيف الريل إلى المحفوظات' : 'أزلنا الريل من المحفوظات';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1500),
        ),
      );
  }

  void _share(BuildContext context) {
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('الرابط جاهز للمشاركة'),
          duration: Duration(milliseconds: 1500),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final creator = state.creatorOf(reel);
    final tags = reel.tags.map((tag) => '#$tag').join('  ');

    return Stack(
      fit: StackFit.expand,
      children: [
        PhotoScene(
          emoji: reel.emoji,
          paletteIndex: reel.paletteIndex,
          emojiScale: 0.42,
          emojiAlignment: const Alignment(0, -0.3),
          topScrim: true,
          bottomScrim: true,
          showWatermark: false,
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 84, 12, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          GradientAvatar(
                            emoji: creator.emoji,
                            paletteIndex: creator.paletteIndex,
                            size: 42,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  creator.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleMedium?.copyWith(
                                    color: Colors.white,
                                    shadows: const [
                                      Shadow(
                                        color: Color(0x99000000),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  creator.handle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textDirection: TextDirection.ltr,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        reel.caption,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          height: 1.45,
                          shadows: const [
                            Shadow(color: Color(0x99000000), blurRadius: 10),
                          ],
                        ),
                      ),
                      if (tags.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          tags,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      if (reel.isMine)
                        SoftPill(
                          label: 'أنت',
                          icon: Icons.auto_awesome_rounded,
                          background: Colors.white.withValues(alpha: 0.2),
                          foreground: Colors.white,
                        )
                      else
                        FollowButton(
                          following: creator.isFollowing,
                          onDark: true,
                          onTap: () => state.toggleFollow(creator.id),
                        ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            Icons.music_note_rounded,
                            size: 16,
                            color: Colors.white.withValues(alpha: 0.88),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              reel.music ?? 'صوت أصلي',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelSmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.88),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SpringLikeButton(
                      vertical: true,
                      onDark: true,
                      isLiked: reel.liked,
                      count: reel.likes,
                      onTap: () => state.toggleLike(reel.id),
                    ),
                    const SizedBox(height: 12),
                    _ReelRailAction(
                      icon: Icons.chat_bubble_outline_rounded,
                      tooltip: 'التعليقات',
                      label: compactCount(reel.commentsCount),
                      onTap: () => _openComments(context),
                    ),
                    const SizedBox(height: 12),
                    _ReelRailAction(
                      icon: reel.saved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      tooltip: reel.saved ? 'إزالة من المحفوظات' : 'احفظ الريل',
                      label: compactCount(reel.saves),
                      active: reel.saved,
                      activeColor: palette.primary,
                      onTap: () => _toggleSave(context),
                    ),
                    const SizedBox(height: 12),
                    _ReelRailAction(
                      icon: Icons.ios_share_rounded,
                      tooltip: 'مشاركة الريل',
                      label: 'شارك',
                      onTap: () => _share(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ReelRailAction extends StatelessWidget {
  const _ReelRailAction({
    required this.icon,
    required this.tooltip,
    required this.label,
    required this.onTap,
    this.active = false,
    this.activeColor,
  });

  final IconData icon;
  final String tooltip;
  final String label;
  final VoidCallback onTap;
  final bool active;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleActionButton(
          icon: icon,
          tooltip: tooltip,
          onTap: onTap,
          iconColor: active ? (activeColor ?? Colors.white) : Colors.white,
        ),
        const SizedBox(height: 5),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            shadows: const [Shadow(color: Color(0x99000000), blurRadius: 8)],
          ),
        ),
      ],
    );
  }
}
