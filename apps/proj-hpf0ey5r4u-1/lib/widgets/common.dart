import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../format.dart';
import '../theme/app_theme.dart';

class LensMark extends StatelessWidget {
  const LensMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      label: 'شعار LensFlow',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFF704D), Color(0xFFC93B20), Color(0xFF5B45E0)],
            stops: [0, 0.58, 1],
          ),
          borderRadius: BorderRadius.circular(size * 0.32),
          boxShadow: [
            BoxShadow(
              color: palette.primary.withValues(alpha: 0.28),
              blurRadius: size * 0.45,
              offset: Offset(0, size * 0.14),
            ),
          ],
        ),
        child: CustomPaint(painter: _LensMarkPainter()),
      ),
    );
  }
}

class _LensMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);
    const cream = Color(0xFFFFF8EE);
    final ringPaint = Paint()
      ..color = cream
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.075
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, s * 0.235, ringPaint);
    canvas.drawCircle(center, s * 0.09, Paint()..color = cream);
    // A small spark in the lens corner: the "flow" of light.
    canvas.drawCircle(
      Offset(size.width * 0.69, size.height * 0.29),
      s * 0.043,
      Paint()..color = const Color(0xFFFFC46B),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GradientAvatar extends StatelessWidget {
  const GradientAvatar({
    super.key,
    required this.emoji,
    required this.paletteIndex,
    this.size = 44,
    this.ring = false,
    this.ringHighlight = true,
  });

  final String emoji;
  final int paletteIndex;
  final double size;
  final bool ring;
  final bool ringHighlight;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final colors = kScenePalettes[paletteIndex % kScenePalettes.length];
    final avatar = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Text(
        emoji,
        textScaler: TextScaler.noScaling,
        style: TextStyle(fontSize: size * 0.46, height: 1.0),
      ),
    );
    if (!ring) return avatar;
    return Container(
      padding: const EdgeInsets.all(2.6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: ringHighlight
              ? [palette.primary, palette.accent, palette.amber]
              : [palette.outline, palette.outline],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(2.2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: palette.bg,
        ),
        child: avatar,
      ),
    );
  }
}

class AvatarStack extends StatelessWidget {
  const AvatarStack({
    super.key,
    required this.actors,
    this.size = 38,
    this.overlap = 13,
  });

  final List<NotificationActor> actors;
  final double size;
  final double overlap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final visible = actors.take(3).toList(growable: false);
    final step = size - overlap;
    final width = size + (visible.isEmpty ? 0 : (visible.length - 1) * step);
    return SizedBox(
      width: width,
      height: size,
      child: Stack(
        children: [
          for (var i = 0; i < visible.length; i++)
            PositionedDirectional(
              start: i * step,
              top: 0,
              child: Container(
                padding: const EdgeInsets.all(2.2),
                decoration: BoxDecoration(
                  color: palette.surface,
                  shape: BoxShape.circle,
                ),
                child: GradientAvatar(
                  emoji: visible[i].emoji,
                  paletteIndex: visible[i].paletteIndex,
                  size: size - 4.4,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A soft, outlined label used for metadata such as "متابَع" or location.
class SoftPill extends StatelessWidget {
  const SoftPill({
    super.key,
    required this.label,
    this.icon,
    this.background,
    this.foreground,
    this.borderColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  });

  final String label;
  final IconData? icon;
  final Color? background;
  final Color? foreground;
  final Color? borderColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final fg = foreground ?? palette.ink;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background ?? palette.surfaceAlt,
        borderRadius: BorderRadius.circular(99),
        border: borderColor == null ? null : Border.all(color: borderColor!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                label,
                maxLines: 1,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Selectable chip with a 48dp target and a non-colour active cue (check icon
/// plus bolder label).
class SelectablePill extends StatelessWidget {
  const SelectablePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.expanded = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final fg = selected ? palette.onPrimary : palette.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? palette.primary : palette.surface,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? palette.primary : palette.outline,
            width: 1.2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (selected)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 5),
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 17,
                        color: fg,
                      ),
                    )
                  else if (icon != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 5),
                      child: Icon(icon, size: 17, color: fg),
                    ),
                  if (expanded)
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: fg,
                              fontWeight:
                                  selected ? FontWeight.w800 : FontWeight.w600,
                            ),
                      ),
                    )
                  else
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: fg,
                            fontWeight:
                                selected ? FontWeight.w800 : FontWeight.w600,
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

class FollowButton extends StatelessWidget {
  const FollowButton({
    super.key,
    required this.following,
    required this.onTap,
    this.onDark = false,
  });

  final bool following;
  final VoidCallback onTap;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final Color bg;
    final Color fg;
    final Color border;
    if (onDark) {
      bg = following ? Colors.white.withValues(alpha: 0.16) : Colors.white;
      fg = following ? Colors.white : palette.ink;
      border = following ? Colors.white.withValues(alpha: 0.55) : Colors.white;
    } else {
      bg = following ? Colors.transparent : palette.primary;
      fg = following ? palette.ink : palette.onPrimary;
      border = following ? palette.outline : palette.primary;
    }
    final radius = BorderRadius.circular(16);
    return Semantics(
      button: true,
      selected: following,
      label: following ? 'إلغاء متابعة الحساب' : 'متابعة الحساب',
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: border, width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          customBorder: RoundedRectangleBorder(borderRadius: radius),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    following ? Icons.check_rounded : Icons.add_rounded,
                    size: 17,
                    color: fg,
                  ),
                  const SizedBox(width: 3),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        following ? 'متابَع' : 'متابعة',
                        maxLines: 1,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: fg,
                              fontWeight: FontWeight.w700,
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
    );
  }
}

class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.count, this.onDark = false});

  final int count;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFC93B20),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color:
              onDark ? Colors.black.withValues(alpha: 0.35) : palette.surface,
          width: 1.5,
        ),
      ),
      child: Text(
        arDigits(count),
        textScaler: TextScaler.noScaling,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.emoji,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionIcon = Icons.add_rounded,
    this.onAction,
  });

  final String emoji;
  final String title;
  final String message;
  final String? actionLabel;
  final IconData actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 92,
              height: 92,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.surfaceAlt,
                border: Border.all(color: palette.outline),
              ),
              child: Text(
                emoji,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(fontSize: 42, height: 1.0),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: text.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: palette.muted),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onAction,
                icon: Icon(actionIcon, size: 20),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 6),
      child: Center(
        child: Container(
          width: 42,
          height: 5,
          decoration: BoxDecoration(
            color: context.palette.outline,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
      ),
    );
  }
}

class SheetSurface extends StatelessWidget {
  const SheetSurface({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: palette.outline.withValues(alpha: 0.7)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 32,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Shared modal bottom sheet helper. [expand] makes a tall sheet that keeps
/// its primary CTA in the thumb zone; otherwise the sheet hugs its content.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool expand = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.58),
    builder: (sheetContext) {
      final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      final sheet = builder(sheetContext);
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: expand
            ? FractionallySizedBox(heightFactor: 0.94, child: sheet)
            : Align(alignment: Alignment.bottomCenter, child: sheet),
      );
    },
  );
}

class SheetHeader extends StatelessWidget {
  const SheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 12, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.headlineSmall),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: text.bodySmall?.copyWith(color: palette.muted),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing! else const SizedBox(width: 4),
        ],
      ),
    );
  }
}

/// Circular icon action used on top of reel media.
class CircleActionButton extends StatelessWidget {
  const CircleActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.badgeCount,
    this.iconColor = Colors.white,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final int? badgeCount;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.black.withValues(alpha: 0.34),
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 50,
              height: 50,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Icon(icon, color: iconColor, size: 24),
                  if (badgeCount != null)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: CountBadge(count: badgeCount!, onDark: true),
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

/// Deterministic ripple-free radial glow used behind empty / hero moments.
class GlowOrb extends StatelessWidget {
  const GlowOrb({
    super.key,
    required this.color,
    this.size = 180,
    this.opacity = 0.35,
  });

  final Color color;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

/// Draws the lens-pattern cover used on the profile header.
class LensCoverPainter extends CustomPainter {
  const LensCoverPainter({required this.foreground});

  final Color foreground;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = foreground.withValues(alpha: 0.26);
    final center = Offset(size.width * 0.82, size.height * 0.2);
    for (var i = 1; i <= 5; i++) {
      canvas.drawCircle(center, i * size.width * 0.095, paint);
    }
    final fill = Paint()..color = foreground.withValues(alpha: 0.10);
    canvas.drawCircle(center, size.width * 0.16, fill);
    final line = Paint()
      ..color = foreground.withValues(alpha: 0.18)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.06, size.height * 0.82),
      Offset(size.width * 0.36, size.height * 0.62),
      line,
    );
    for (var i = 0; i < 12; i++) {
      final angle = -math.pi / 2 + i * math.pi / 7;
      final inner = Offset(
        center.dx + math.cos(angle) * size.width * 0.18,
        center.dy + math.sin(angle) * size.width * 0.18,
      );
      final outer = Offset(
        center.dx + math.cos(angle) * size.width * 0.22,
        center.dy + math.sin(angle) * size.width * 0.22,
      );
      canvas.drawLine(inner, outer, line);
    }
  }

  @override
  bool shouldRepaint(covariant LensCoverPainter oldDelegate) =>
      oldDelegate.foreground != foreground;
}
