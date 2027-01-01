import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/note.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_text.dart';

class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.category,
    required this.index,
    required this.onTap,
    required this.onTogglePinned,
  });

  final Note note;
  final NoteCategory category;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onTogglePinned;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = AppMotion.reduced(context);
    final duration = AppMotion.stagger(context, index);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: reduceMotion ? 1 : 0, end: 1),
      duration: duration,
      curve: AppMotion.emphasized,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 12),
            child: child,
          ),
        );
      },
      child: _PressableCard(
        note: note,
        category: category,
        onTap: onTap,
        onTogglePinned: onTogglePinned,
      ),
    );
  }
}

class _PressableCard extends StatefulWidget {
  const _PressableCard({
    required this.note,
    required this.category,
    required this.onTap,
    required this.onTogglePinned,
  });

  final Note note;
  final NoteCategory category;
  final VoidCallback onTap;
  final VoidCallback onTogglePinned;

  @override
  State<_PressableCard> createState() => _PressableCardState();
}

class _PressableCardState extends State<_PressableCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final reduceMotion = AppMotion.reduced(context);
    final categoryColor = widget.category.colorFor(theme.brightness);
    final note = widget.note;

    return AnimatedScale(
      scale: _pressed && !reduceMotion ? 0.985 : 1,
      duration: AppMotion.adaptive(context, AppMotion.quick),
      curve: Curves.easeOut,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.card),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.26 : 0.06),
              blurRadius: 18,
              offset: const Offset(0, 6),
              spreadRadius: -4,
            ),
          ],
        ),
        child: Material(
          color: scheme.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.card),
            side: BorderSide(
              color: scheme.outlineVariant.withValues(
                alpha: isDark ? 0.72 : 0.85,
              ),
            ),
          ),
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (value) {
              if (_pressed != value) {
                setState(() => _pressed = value);
              }
            },
            child: Stack(
              children: <Widget>[
                Positioned(
                  top: 0,
                  bottom: 0,
                  right: 0,
                  width: 5,
                  child: ColoredBox(color: categoryColor),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 20, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: <Widget>[
                                  _CategoryPill(
                                    category: widget.category,
                                    color: categoryColor,
                                    isDark: isDark,
                                  ),
                                  if (note.pinned) const _ReviewTag(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          _PinButton(
                            pinned: note.pinned,
                            onPressed: widget.onTogglePinned,
                          ),
                        ],
                      ),
                      Text(
                        note.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge,
                      ),
                      if (note.body.trim().isNotEmpty) ...<Widget>[
                        const SizedBox(height: 5),
                        Text(
                          note.body.trim(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(top: 1.5),
                            child: Icon(
                              Icons.schedule_rounded,
                              size: 15,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'آخر تعديل ${formatRelative(note.updatedAt)}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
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
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.category,
    required this.color,
    required this.isDark,
  });

  final NoteCategory category;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.20 : 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(category.icon, size: 15, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              category.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewTag extends StatelessWidget {
  const _ReviewTag();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.star_rounded,
            size: 13,
            color: scheme.onSecondaryContainer,
          ),
          const SizedBox(width: 4),
          Text(
            'للمراجعة',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSecondaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PinButton extends StatefulWidget {
  const _PinButton({required this.pinned, required this.onPressed});

  final bool pinned;
  final VoidCallback onPressed;

  @override
  State<_PinButton> createState() => _PinButtonState();
}

class _PinButtonState extends State<_PinButton> {
  double _scale = 1;

  void _handleTap() {
    HapticFeedback.selectionClick();
    if (!AppMotion.reduced(context)) {
      setState(() => _scale = 0.82);
      Future<void>.delayed(const Duration(milliseconds: 150), () {
        if (!mounted) return;
        setState(() => _scale = 1);
      });
    }
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pinned = widget.pinned;

    return AnimatedScale(
      scale: _scale,
      duration: AppMotion.adaptive(
        context,
        const Duration(milliseconds: 220),
      ),
      curve: Curves.easeOutBack,
      child: IconButton(
        onPressed: _handleTap,
        tooltip: pinned
            ? 'إلغاء تثبيت الملاحظة من المراجعة'
            : 'تثبيت الملاحظة للمراجعة',
        style: IconButton.styleFrom(
          backgroundColor:
              pinned ? scheme.secondaryContainer : scheme.surfaceContainer,
          foregroundColor:
              pinned ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
          minimumSize: const Size(48, 48),
          shape: const CircleBorder(),
        ),
        icon: AnimatedSwitcher(
          duration:
              AppMotion.adaptive(context, const Duration(milliseconds: 180)),
          transitionBuilder: (child, animation) {
            return ScaleTransition(
              scale: animation,
              child: FadeTransition(opacity: animation, child: child),
            );
          },
          child: Icon(
            pinned ? Icons.star_rounded : Icons.star_outline_rounded,
            key: ValueKey<bool>(pinned),
            size: 24,
          ),
        ),
      ),
    );
  }
}
