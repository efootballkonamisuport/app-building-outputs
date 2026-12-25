import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'photo_scene.dart';

Future<void> showCommentsSheet(
  BuildContext context,
  AppState state,
  String postId,
) {
  return showAppSheet<void>(
    context,
    expand: true,
    builder: (_) => CommentsSheet(state: state, postId: postId),
  );
}

Future<void> showCreatorSheet(
  BuildContext context,
  AppState state,
  String creatorId,
) {
  return showAppSheet<void>(
    context,
    builder: (_) => CreatorSheet(state: state, creatorId: creatorId),
  );
}

Future<PostKind?> showComposeSheet(BuildContext context, AppState state) {
  return showAppSheet<PostKind>(
    context,
    expand: true,
    builder: (_) => ComposeSheet(state: state),
  );
}

Future<void> showSettingsSheet(BuildContext context, AppState state) {
  return showAppSheet<void>(
    context,
    builder: (_) => SettingsSheet(state: state),
  );
}

Future<void> showNotificationDetailSheet(
  BuildContext context,
  AppState state,
  String groupId, {
  ValueChanged<String>? onOpenPost,
}) {
  return showAppSheet<void>(
    context,
    builder: (_) => NotificationDetailSheet(
      state: state,
      groupId: groupId,
      onOpenPost: onOpenPost,
    ),
  );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: context.palette.ink,
            fontWeight: FontWeight.w800,
          ),
    );
  }
}

class _SheetCloseButton extends StatelessWidget {
  const _SheetCloseButton();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'إغلاق',
      onPressed: () => Navigator.of(context).pop(),
      icon: const Icon(Icons.close_rounded),
    );
  }
}

// ---------------------------------------------------------------------------
// Comments
// ---------------------------------------------------------------------------

class CommentsSheet extends StatefulWidget {
  const CommentsSheet({super.key, required this.state, required this.postId});

  final AppState state;
  final String postId;

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      HapticFeedback.selectionClick();
      return;
    }
    HapticFeedback.lightImpact();
    widget.state.addComment(widget.postId, text);
    _controller.clear();
    _focusNode.requestFocus();
    final reduce = context.reduceMotion;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: reduce ? const Duration(milliseconds: 1) : AppMotion.base,
        curve: AppMotion.enter,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final post = widget.state.posts.firstWhere(
          (item) => item.id == widget.postId,
        );
        final comments = widget.state.commentsFor(widget.postId);
        final subtitle =
            '${arDigits(post.commentsCount)} تعليقاً · ${post.kind == PostKind.reel ? 'على الريل' : 'على المنشور'}';
        return SheetSurface(
          child: Column(
            children: [
              const SheetHandle(),
              SheetHeader(
                title: 'التعليقات',
                subtitle: subtitle,
                trailing: const _SheetCloseButton(),
              ),
              Divider(height: 1, color: palette.outline),
              Expanded(
                child: comments.isEmpty
                    ? const EmptyState(
                        emoji: '💬',
                        title: 'كن أول من يعلّق',
                        message: 'شارك رأيك في هذه اللحظة بكلمة لطيفة.',
                      )
                    : ListView.separated(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                        itemCount: comments.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (context, index) =>
                            _CommentTile(comment: comments[index]),
                      ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: palette.surface,
                  border: Border(
                    top: BorderSide(
                        color: palette.outline.withValues(alpha: 0.8)),
                  ),
                ),
                padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 12, 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        minLines: 1,
                        maxLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: const InputDecoration(
                          hintText: 'اكتب تعليقاً لطيفاً…',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'إرسال التعليق',
                      onPressed: _send,
                      style: IconButton.styleFrom(
                        backgroundColor: palette.primary,
                        foregroundColor: palette.onPrimary,
                        minimumSize: const Size(50, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.send_rounded, size: 20),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({required this.comment});

  final CommentItem comment;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GradientAvatar(
          emoji: comment.emoji,
          paletteIndex: comment.paletteIndex,
          size: 40,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(comment.authorName, style: textTheme.titleSmall),
                  Text(
                    comment.timeLabel,
                    style: textTheme.labelSmall?.copyWith(color: palette.muted),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(comment.text, style: textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Compose
// ---------------------------------------------------------------------------

class ComposeSheet extends StatefulWidget {
  const ComposeSheet({super.key, required this.state});

  final AppState state;

  @override
  State<ComposeSheet> createState() => _ComposeSheetState();
}

class _ComposeSheetState extends State<ComposeSheet> {
  static const _emojis = ['📸', '🌇', '🎞️', '🏙️', '✨', '🌙', '🎨', '🛹', '☕'];
  static const _quickTags = ['#تصوير', '#غروب', '#شارع', '#ألوان'];

  final TextEditingController _caption = TextEditingController();
  PostKind _kind = PostKind.photo;
  int _paletteIndex = 0;
  String _emoji = '📸';

  bool get _canPublish => _caption.text.trim().isNotEmpty;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  void _appendTag(String tag) {
    if (_caption.text.contains(tag)) return;
    HapticFeedback.selectionClick();
    final current = _caption.text.trimRight();
    final next = current.isEmpty ? tag : '$current $tag';
    _caption.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    setState(() {});
  }

  void _publish() {
    if (!_canPublish) return;
    HapticFeedback.mediumImpact();
    widget.state.addPost(
      caption: _caption.text,
      emoji: _emoji,
      paletteIndex: _paletteIndex,
      kind: _kind,
    );
    Navigator.of(context).pop(_kind);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final scene = PhotoScene(
      key: ValueKey('$_kind-$_paletteIndex-$_emoji'),
      emoji: _emoji,
      paletteIndex: _paletteIndex,
      tag: kSceneMoodNames[_paletteIndex],
      emojiScale: 0.42,
    );
    return SheetSurface(
      child: Column(
        children: [
          const SheetHandle(),
          SheetHeader(
            title: 'لحظة جديدة',
            subtitle: 'اختر شكل اللحظة، ودع الصورة تتكلم.',
            trailing: const _SheetCloseButton(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SelectablePill(
                          label: 'منشور',
                          icon: Icons.photo_outlined,
                          selected: _kind == PostKind.photo,
                          expanded: true,
                          onTap: () => setState(() => _kind = PostKind.photo),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SelectablePill(
                          label: 'ريل',
                          icon: Icons.play_circle_outline_rounded,
                          selected: _kind == PostKind.reel,
                          expanded: true,
                          onTap: () => setState(() => _kind = PostKind.reel),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: AspectRatio(
                      aspectRatio: _kind == PostKind.reel ? 16 / 9 : 4 / 3,
                      child: AnimatedSwitcher(
                        duration: context.reduceMotion
                            ? const Duration(milliseconds: 1)
                            : AppMotion.base,
                        switchInCurve: AppMotion.enter,
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: Tween<double>(
                              begin: 0.985,
                              end: 1,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        child: scene,
                      ),
                    ),
                  ),
                  if (_kind == PostKind.reel) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          Icons.play_circle_outline_rounded,
                          size: 18,
                          color: palette.accent,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'سيظهر الريل مباشرة في تبويب ريلز.',
                            style: textTheme.bodySmall?.copyWith(
                              color: palette.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 18),
                  const _FieldLabel('المزاج'),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: Row(
                      children: [
                        for (var i = 0; i < kScenePalettes.length; i++)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: _PaletteSwatch(
                              index: i,
                              selected: _paletteIndex == i,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _paletteIndex = i);
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const _FieldLabel('رمز اللحظة'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final emoji in _emojis)
                        _EmojiChoice(
                          emoji: emoji,
                          selected: _emoji == emoji,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _emoji = emoji);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const _FieldLabel('الوصف'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _caption,
                    minLines: 3,
                    maxLines: 5,
                    maxLength: 140,
                    textCapitalization: TextCapitalization.sentences,
                    keyboardType: TextInputType.multiline,
                    onChanged: (_) => setState(() {}),
                    buildCounter: (
                      context, {
                      required currentLength,
                      required isFocused,
                      required maxLength,
                    }) {
                      return Text(
                        '${arDigits(currentLength)} / ${arDigits(maxLength ?? 140)}',
                        style: textTheme.labelSmall?.copyWith(
                          color: palette.muted,
                        ),
                      );
                    },
                    decoration: const InputDecoration(
                      hintText: 'ما الذي جعل هذه اللحظة مميزة؟',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tag in _quickTags)
                        _QuickTag(label: tag, onTap: () => _appendTag(tag)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: palette.surface,
              border: Border(
                top: BorderSide(color: palette.outline.withValues(alpha: 0.8)),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _canPublish ? _publish : null,
                    icon: Icon(
                      _kind == PostKind.photo
                          ? Icons.auto_awesome_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    label: const Text('انشر اللحظة'),
                  ),
                ),
                if (!_canPublish) ...[
                  const SizedBox(height: 8),
                  Text(
                    'أضف وصفاً بسيطاً لنتمكن من نشر لحظتك.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(color: palette.muted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaletteSwatch extends StatelessWidget {
  const _PaletteSwatch({
    required this.index,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final colors = kScenePalettes[index];
    return Semantics(
      button: true,
      selected: selected,
      label: 'خلفية ${kSceneMoodNames[index]}',
      child: Tooltip(
        message: kSceneMoodNames[index],
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: AnimatedContainer(
                  duration: context.reduceMotion
                      ? const Duration(milliseconds: 1)
                      : AppMotion.fast,
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: colors,
                    ),
                    border: Border.all(
                      color: selected ? palette.ink : palette.surface,
                      width: selected ? 2.6 : 2,
                    ),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: palette.ink.withValues(alpha: 0.18),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: selected
                      ? const Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmojiChoice extends StatelessWidget {
  const _EmojiChoice({
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: 'رمز $emoji',
      child: Material(
        color: selected ? palette.primarySoft : palette.surfaceAlt,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? palette.primary : Colors.transparent,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  emoji,
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(fontSize: 24, height: 1.0),
                ),
                if (selected)
                  PositionedDirectional(
                    bottom: 2,
                    end: 2,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: palette.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 11,
                        color: palette.onPrimary,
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

class _QuickTag extends StatelessWidget {
  const _QuickTag({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.surfaceAlt,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: palette.accent,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Creator card
// ---------------------------------------------------------------------------

class CreatorSheet extends StatelessWidget {
  const CreatorSheet({super.key, required this.state, required this.creatorId});

  final AppState state;
  final String creatorId;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final creator = state.creators.firstWhere(
          (item) => item.id == creatorId,
        );
        final palette = context.palette;
        final textTheme = Theme.of(context).textTheme;
        final postCount =
            state.posts.where((post) => post.creatorId == creator.id).length;
        final isMe = creator.id == 'me';
        final firstName = creator.name.split(' ').first;
        final maxHeight = MediaQuery.sizeOf(context).height * 0.86;
        return SheetSurface(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SheetHandle(),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 8, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child:
                            Text('بطاقة المبدع', style: textTheme.titleLarge),
                      ),
                      const _SheetCloseButton(),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    child: Column(
                      children: [
                        GradientAvatar(
                          emoji: creator.emoji,
                          paletteIndex: creator.paletteIndex,
                          size: 96,
                          ring: true,
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 6,
                          runSpacing: 2,
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              creator.name,
                              textAlign: TextAlign.center,
                              style: textTheme.headlineSmall,
                            ),
                            if (isMe)
                              Icon(
                                Icons.verified_rounded,
                                size: 20,
                                color: palette.accent,
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          creator.handle,
                          textDirection: TextDirection.ltr,
                          style: textTheme.bodySmall?.copyWith(
                            color: palette.muted,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          creator.bio,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: palette.muted,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            _StatChip(
                              value: arDigits(postCount),
                              label: 'منشور',
                            ),
                            _StatChip(
                              value: compactCount(creator.followers),
                              label: 'متابع',
                            ),
                            const _StatChip(value: '٢٠٢٤', label: 'مبدع منذ'),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: isMe
                              ? OutlinedButton.icon(
                                  onPressed: () {
                                    HapticFeedback.selectionClick();
                                    Navigator.of(context).pop();
                                  },
                                  icon:
                                      const Icon(Icons.edit_rounded, size: 20),
                                  label: const Text('هذا حسابك'),
                                )
                              : creator.isFollowing
                                  ? OutlinedButton.icon(
                                      onPressed: () {
                                        HapticFeedback.selectionClick();
                                        state.toggleFollow(creator.id);
                                      },
                                      icon: const Icon(Icons.check_rounded,
                                          size: 20),
                                      label: Text('تتابع $firstName'),
                                    )
                                  : FilledButton.icon(
                                      onPressed: () {
                                        HapticFeedback.lightImpact();
                                        state.toggleFollow(creator.id);
                                      },
                                      icon: const Icon(Icons.add_rounded,
                                          size: 20),
                                      label: Text('متابعة $firstName'),
                                    ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(color: palette.muted),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Settings
// ---------------------------------------------------------------------------

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final palette = context.palette;
        final textTheme = Theme.of(context).textTheme;
        final maxHeight = MediaQuery.sizeOf(context).height * 0.86;
        return SheetSurface(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SheetHandle(),
                  SheetHeader(
                    title: 'الإعدادات',
                    subtitle: 'اجعل LensFlow يشبهك أكثر.',
                    trailing: const _SheetCloseButton(),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _FieldLabel('المظهر'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            SelectablePill(
                              label: 'تلقائي',
                              icon: Icons.brightness_auto_rounded,
                              selected: state.themeMode == ThemeMode.system,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                state.setThemeMode(ThemeMode.system);
                              },
                            ),
                            SelectablePill(
                              label: 'فاتح',
                              icon: Icons.light_mode_rounded,
                              selected: state.themeMode == ThemeMode.light,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                state.setThemeMode(ThemeMode.light);
                              },
                            ),
                            SelectablePill(
                              label: 'داكن',
                              icon: Icons.dark_mode_rounded,
                              selected: state.themeMode == ThemeMode.dark,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                state.setThemeMode(ThemeMode.dark);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        const _FieldLabel('الإشعارات'),
                        const SizedBox(height: 8),
                        Material(
                          color: palette.surfaceAlt,
                          borderRadius: BorderRadius.circular(20),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              state.setNotificationGrouping(
                                !state.groupNotifications,
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: palette.accentSoft,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      Icons.auto_awesome_motion_rounded,
                                      size: 21,
                                      color: palette.accent,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'تجميع الإشعارات',
                                          style: textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'نجمع الإعجابات والتعليقات على المنشور نفسه في بطاقة واحدة.',
                                          style: textTheme.bodySmall?.copyWith(
                                            color: palette.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Switch(
                                    value: state.groupNotifications,
                                    onChanged: (value) {
                                      HapticFeedback.selectionClick();
                                      state.setNotificationGrouping(value);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: state.groupNotifications
                                ? palette.primarySoft
                                : palette.accentSoft,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                state.groupNotifications
                                    ? Icons.lightbulb_rounded
                                    : Icons.info_rounded,
                                size: 21,
                                color: state.groupNotifications
                                    ? palette.primary
                                    : palette.accent,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.groupNotifications
                                          ? 'كيف نجمّعها؟'
                                          : 'التجميع متوقف الآن',
                                      style: textTheme.titleSmall,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      state.groupNotifications
                                          ? 'إذا تفاعل ١٤ شخصاً مع المنشور نفسه، تصلك بطاقة واحدة بدلاً من ١٤ إشعاراً. يمكنك إيقاف التجميع في أي وقت.'
                                          : 'ستظهر كل إعجاب وكل تعليق كإشعار منفصل. يمكنك تشغيل التجميع من الأعلى.',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: palette.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            LensMark(size: 30),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'LensFlow · الإصدار ١٫٠',
                                style: textTheme.bodySmall?.copyWith(
                                  color: palette.muted,
                                ),
                              ),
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
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Grouped notification detail
// ---------------------------------------------------------------------------

class NotificationDetailSheet extends StatelessWidget {
  const NotificationDetailSheet({
    super.key,
    required this.state,
    required this.groupId,
    this.onOpenPost,
  });

  final AppState state;
  final String groupId;
  final ValueChanged<String>? onOpenPost;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final group = state.notifications.firstWhere(
          (item) => item.id == groupId,
        );
        final palette = context.palette;
        final textTheme = Theme.of(context).textTheme;
        final String title;
        final String section;
        final String actorAction;
        switch (group.type) {
          case NotificationType.likes:
            title = 'إعجابات بمنشورك';
            section = 'الإعجابات';
            actorAction = 'إعجاب بمنشورك';
            break;
          case NotificationType.comments:
            title = 'تعليقات على منشورك';
            section = 'التعليقات';
            actorAction = 'تعليق جديد';
            break;
          case NotificationType.follows:
            title = 'متابعون جدد';
            section = 'المتابعون';
            actorAction = 'متابع جديد';
            break;
        }
        final extra = group.count - group.actors.length;
        final maxHeight = MediaQuery.sizeOf(context).height * 0.9;
        final hasTarget = group.targetPostId != null && onOpenPost != null;

        return SheetSurface(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SheetHandle(),
                SheetHeader(
                  title: title,
                  subtitle:
                      '${arDigits(group.count)} تفاعل · ${group.timeLabel}',
                  trailing: const _SheetCloseButton(),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (group.targetLabel != null) ...[
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: SizedBox(
                                  width: 64,
                                  height: 76,
                                  child: PhotoScene(
                                    emoji: group.targetEmoji,
                                    paletteIndex: group.targetPaletteIndex,
                                    showWatermark: false,
                                    emojiScale: 0.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      group.targetLabel!,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Icon(
                                          group.targetIsReel
                                              ? Icons.play_circle_fill_rounded
                                              : Icons.photo_camera_back_rounded,
                                          size: 16,
                                          color: palette.accent,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          group.targetIsReel ? 'ريل' : 'منشور',
                                          style: textTheme.labelSmall?.copyWith(
                                            color: palette.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Divider(height: 1, color: palette.outline),
                          const SizedBox(height: 16),
                        ],
                        _FieldLabel(section),
                        const SizedBox(height: 10),
                        for (final actor in group.actors)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GradientAvatar(
                                  emoji: actor.emoji,
                                  paletteIndex: actor.paletteIndex,
                                  size: 42,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(actor.name,
                                          style: textTheme.titleSmall),
                                      const SizedBox(height: 2),
                                      if (actor.detail != null)
                                        Text(
                                          '«${actor.detail}»',
                                          style: textTheme.bodyMedium,
                                        )
                                      else
                                        Text(
                                          actorAction,
                                          style: textTheme.bodySmall?.copyWith(
                                            color: palette.muted,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (extra > 0)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: SoftPill(
                              icon: Icons.groups_rounded,
                              label:
                                  'و${arDigits(extra)} آخرين ضمن الإشعار نفسه',
                              background: palette.accentSoft,
                              foreground: palette.accent,
                            ),
                          ),
                        if (group.type == NotificationType.follows)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'افتح بطاقة أي متابع جديد من قائمة الإشعارات للتعرف على أعماله.',
                              style: textTheme.bodySmall?.copyWith(
                                color: palette.muted,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: palette.surface,
                    border: Border(
                      top: BorderSide(
                        color: palette.outline.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: hasTarget
                        ? FilledButton.icon(
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              state.markNotificationRead(group.id);
                              Navigator.of(context).pop();
                              onOpenPost!(group.targetPostId!);
                            },
                            icon: Icon(
                              group.targetIsReel
                                  ? Icons.play_arrow_rounded
                                  : Icons.visibility_rounded,
                            ),
                            label: Text(
                              group.targetIsReel
                                  ? 'مشاهدة الريل'
                                  : 'عرض المنشور',
                            ),
                          )
                        : FilledButton.icon(
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              Navigator.of(context).pop();
                            },
                            icon: const Icon(Icons.done_rounded),
                            label: const Text('تم'),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
