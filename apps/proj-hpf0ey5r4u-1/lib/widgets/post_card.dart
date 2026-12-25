import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'like_button.dart';
import 'photo_scene.dart';
import 'sheets.dart';

/// Feed post laid out as an editorial card: creator strip, full-bleed scene
/// with a tag, caption, then a quiet action bar with one springy primary.
class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.state, required this.post});

  final AppState state;
  final FeedPost post;

  Future<void> _openCreator(BuildContext context) async {
    HapticFeedback.selectionClick();
    await showCreatorSheet(context, state, post.creatorId);
  }

  Future<void> _openComments(BuildContext context) async {
    HapticFeedback.selectionClick();
    await showCommentsSheet(context, state, post.id);
  }

  void _toggleSave(BuildContext context) {
    HapticFeedback.selectionClick();
    state.toggleSave(post.id);
    final message = post.saved
        ? 'أُضيفت اللحظة إلى المحفوظات'
        : 'أزلنا اللحظة من المحفوظات';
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
    final creator = state.creatorOf(post);
    final metaParts = <String>[
      if ((post.location ?? '').isNotEmpty) post.location!,
      post.timeLabel,
    ];
    final tag = post.tags.isNotEmpty
        ? post.tags.first
        : kSceneMoodNames[post.paletteIndex % kSceneMoodNames.length];
    final saveLabel = post.saved ? 'إزالة من المحفوظات' : 'احفظ المنشور';

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: palette.outline.withValues(alpha: 0.9)),
        boxShadow: [
          BoxShadow(
            color: palette.shadow.withValues(alpha: 0.07),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
            child: Row(
              children: [
                Material(
                  color: Colors.transparent,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _openCreator(context),
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: GradientAvatar(
                          emoji: creator.emoji,
                          paletteIndex: creator.paletteIndex,
                          size: 42,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _openCreator(context),
                      borderRadius: BorderRadius.circular(12),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 3,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                creator.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium,
                              ),
                              const SizedBox(height: 1),
                              Text(
                                metaParts.join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelSmall?.copyWith(
                                  color: palette.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (post.isMine)
                  SoftPill(
                    label: 'أنت',
                    icon: Icons.auto_awesome_rounded,
                    background: palette.accentSoft,
                    foreground: palette.accent,
                  )
                else
                  FollowButton(
                    following: creator.isFollowing,
                    onTap: () => state.toggleFollow(creator.id),
                  ),
              ],
            ),
          ),
          AspectRatio(
            aspectRatio: 4 / 5,
            child: _LikeableMedia(
              state: state,
              post: post,
              child: PhotoScene(
                emoji: post.emoji,
                paletteIndex: post.paletteIndex,
                tag: tag,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 10, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(post.caption, style: textTheme.bodyLarge),
                if (post.tags.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    children: [
                      for (final item in post.tags)
                        Text(
                          '#$item',
                          style: textTheme.labelMedium?.copyWith(
                            color: palette.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: SpringLikeButton(
                              isLiked: post.liked,
                              count: post.likes,
                              onTap: () => state.toggleLike(post.id),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Flexible(
                            child: _CommentAction(
                              count: post.commentsCount,
                              onTap: () => _openComments(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _QuietAction(
                      icon: post.saved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      tooltip: saveLabel,
                      active: post.saved,
                      onTap: () => _toggleSave(context),
                    ),
                    _QuietAction(
                      icon: Icons.ios_share_rounded,
                      tooltip: 'مشاركة المنشور',
                      onTap: () => _share(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LikeableMedia extends StatefulWidget {
  const _LikeableMedia({
    required this.state,
    required this.post,
    required this.child,
  });

  final AppState state;
  final FeedPost post;
  final Widget child;

  @override
  State<_LikeableMedia> createState() => _LikeableMediaState();
}

class _LikeableMediaState extends State<_LikeableMedia>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  bool _showBurst = false;

  @override
  void initState() {
    super.initState();
    _burst.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _showBurst = false);
      }
    });
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    final post = widget.post;
    if (!post.liked) {
      HapticFeedback.mediumImpact();
      widget.state.toggleLike(post.id);
    } else {
      HapticFeedback.lightImpact();
    }
    if (context.reduceMotion) return;
    setState(() => _showBurst = true);
    _burst.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onDoubleTap: _handleDoubleTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (_showBurst)
            IgnorePointer(
              child: Center(
                child: AnimatedBuilder(
                  animation: _burst,
                  builder: (context, child) {
                    final progress = _burst.value;
                    final pop = Curves.easeOutBack.transform(
                      (progress / 0.62).clamp(0.0, 1.0),
                    );
                    final opacity = progress < 0.58
                        ? 1.0
                        : ((1 - progress) / 0.42).clamp(0.0, 1.0);
                    return Opacity(
                      opacity: opacity,
                      child: Transform.scale(
                        scale: 0.55 + 0.6 * pop,
                        child: child,
                      ),
                    );
                  },
                  child: Icon(
                    Icons.favorite_rounded,
                    size: 104,
                    color: Colors.white.withValues(alpha: 0.95),
                    shadows: const [
                      Shadow(color: Color(0x66000000), blurRadius: 28),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CommentAction extends StatelessWidget {
  const _CommentAction({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: 'التعليقات، ${arDigits(count)} تعليق',
      child: Tooltip(
        message: 'التعليقات',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 22,
                      color: palette.muted,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          compactCount(count),
                          maxLines: 1,
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: palette.muted,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuietAction extends StatelessWidget {
  const _QuietAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      toggled: active,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Center(
                child: Icon(
                  icon,
                  size: 23,
                  color: active ? palette.primary : palette.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
