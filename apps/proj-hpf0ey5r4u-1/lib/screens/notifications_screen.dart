import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/photo_scene.dart';
import '../widgets/sheets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.state,
    required this.onOpenPost,
  });

  final AppState state;
  final ValueChanged<String> onOpenPost;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationType? _filter;

  Future<void> _openEntry(NotificationEntry entry) async {
    HapticFeedback.selectionClick();
    widget.state.markNotificationRead(entry.groupId);
    await showNotificationDetailSheet(
      context,
      widget.state,
      entry.groupId,
      onOpenPost: widget.onOpenPost,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final state = widget.state;
    final grouped = state.groupNotifications;
    final entries = state.notificationEntries(filter: _filter);
    final unreadGroups = state.unreadGroupCount;
    final filters = <(String, NotificationType?)>[
      ('الكل', null),
      ('إعجابات', NotificationType.likes),
      ('تعليقات', NotificationType.comments),
      ('متابعون', NotificationType.follows),
    ];

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الإشعارات', style: textTheme.displayMedium),
                  const SizedBox(height: 6),
                  Text(
                    'كل تفاعل يصل مرة واحدة، ومرتباً حسب المنشور.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.muted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SoftPill(
                        icon: unreadGroups > 0
                            ? Icons.mark_chat_unread_rounded
                            : Icons.done_all_rounded,
                        label: unreadGroups > 0
                            ? (unreadGroups == 1
                                ? 'مجموعة جديدة بانتظارك'
                                : '${arDigits(unreadGroups)} مجموعات جديدة بانتظارك')
                            : 'كل شيء مقروء',
                        background: unreadGroups > 0
                            ? palette.primarySoft
                            : palette.surfaceAlt,
                        foreground: unreadGroups > 0
                            ? palette.primary
                            : palette.success,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                      ),
                      if (unreadGroups > 0)
                        TextButton.icon(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            state.markAllNotificationsRead();
                          },
                          icon: const Icon(Icons.done_all_rounded, size: 18),
                          label: const Text('تحديد الكل كمقروء'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: grouped
                          ? palette.accentSoft.withValues(alpha: 0.72)
                          : palette.surfaceAlt,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          grouped
                              ? Icons.auto_awesome_rounded
                              : Icons.layers_clear_rounded,
                          size: 19,
                          color: grouped ? palette.accent : palette.muted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            grouped
                                ? 'جمعنا التفاعلات المتشابهة في بطاقة واحدة.'
                                : 'التجميع متوقف، كل تفاعل يظهر على حدة.',
                            style: textTheme.bodySmall?.copyWith(
                              color: grouped ? palette.ink : palette.muted,
                            ),
                          ),
                        ),
                        if (!grouped)
                          TextButton(
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              state.setNotificationGrouping(true);
                            },
                            child: const Text('شغّل التجميع'),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.only(start: 20),
              clipBehavior: Clip.none,
              child: Row(
                children: [
                  for (var i = 0; i < filters.length; i++)
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        end: i == filters.length - 1 ? 20 : 8,
                      ),
                      child: SelectablePill(
                        label: filters[i].$1,
                        selected: _filter == filters[i].$2,
                        onTap: () => setState(() => _filter = filters[i].$2),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (entries.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                emoji: '📭',
                title: 'لا إشعارات هنا',
                message: _filter == null
                    ? 'عندما يتفاعل أحد مع لحظاتك، ستجد إشعاراته هنا مجمّعة ومرتبة.'
                    : 'لا توجد إشعارات من هذا النوع حالياً. جرّب تصنيفاً آخر.',
                actionLabel: _filter == null ? null : 'عرض كل الإشعارات',
                actionIcon: Icons.all_inclusive_rounded,
                onAction: _filter == null
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        setState(() => _filter = null);
                      },
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _NotificationCard(
                      entry: entries[index],
                      grouped: grouped,
                      onTap: () => _openEntry(entries[index]),
                    ),
                  ),
                  childCount: entries.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.entry,
    required this.grouped,
    required this.onTap,
  });

  final NotificationEntry entry;
  final bool grouped;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final unread = !entry.isRead;
    final hasTarget = entry.targetLabel != null;
    return Semantics(
      button: true,
      label: entry.title,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: unread
                ? palette.primary.withValues(alpha: 0.46)
                : palette.outline,
            width: unread ? 1.4 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: palette.shadow.withValues(alpha: unread ? 0.08 : 0.04),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 4,
                    height: hasTarget ? 74 : 56,
                    decoration: BoxDecoration(
                      color: unread ? palette.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  const SizedBox(width: 10),
                  AvatarStack(actors: entry.actors, size: 38),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (unread)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: palette.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'جديد',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: palette.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Text(
                          entry.title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight:
                                unread ? FontWeight.w800 : FontWeight.w600,
                            height: 1.42,
                          ),
                        ),
                        if (entry.body != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            entry.body!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: palette.muted,
                            ),
                          ),
                        ],
                        const SizedBox(height: 7),
                        Wrap(
                          spacing: 7,
                          runSpacing: 5,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (grouped && entry.count > 1)
                              SoftPill(
                                icon: Icons.auto_awesome_motion_rounded,
                                label: '${arDigits(entry.count)} تفاعل',
                                background: palette.accentSoft,
                                foreground: palette.accent,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                              ),
                            Text(
                              entry.timeLabel,
                              style: textTheme.labelSmall?.copyWith(
                                color: palette.muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (hasTarget) ...[
                    const SizedBox(width: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        width: 54,
                        height: 68,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            PhotoScene(
                              emoji: entry.targetEmoji,
                              paletteIndex: entry.targetPaletteIndex,
                              showWatermark: false,
                              emojiScale: 0.54,
                            ),
                            if (entry.targetIsReel)
                              PositionedDirectional(
                                top: 5,
                                end: 5,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.45),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.play_arrow_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
