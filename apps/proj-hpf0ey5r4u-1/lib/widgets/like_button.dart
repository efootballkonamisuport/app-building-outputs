import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../theme/app_theme.dart';

/// The signature interaction of LensFlow: a springy like control that gives a
/// tactile little bounce and pairs with a light haptic. It works both as a
/// feed action and as the vertical rail action on reels.
class SpringLikeButton extends StatefulWidget {
  const SpringLikeButton({
    super.key,
    required this.isLiked,
    required this.count,
    required this.onTap,
    this.onDark = false,
    this.vertical = false,
  });

  final bool isLiked;
  final int count;
  final VoidCallback onTap;
  final bool onDark;
  final bool vertical;

  @override
  State<SpringLikeButton> createState() => _SpringLikeButtonState();
}

class _SpringLikeButtonState extends State<SpringLikeButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
    value: 1.0,
  );

  @override
  void didUpdateWidget(covariant SpringLikeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLiked == widget.isLiked) return;
    if (context.reduceMotion) {
      _controller.value = 1.0;
      return;
    }
    _controller.value = 0.66;
    _controller.animateWith(
      SpringSimulation(AppMotion.spring, 0.66, 1.0, 9.0),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final likedColor =
        widget.onDark ? const Color(0xFFFF9A82) : palette.primary;
    final idleColor = widget.onDark ? Colors.white : palette.muted;
    final iconColor = widget.isLiked ? likedColor : idleColor;
    final countColor = widget.onDark
        ? Colors.white
        : (widget.isLiked ? palette.primary : palette.muted);
    final semanticLabel = widget.isLiked
        ? 'إلغاء الإعجاب، ${arDigits(widget.count)} إعجاب'
        : 'أعجبني، ${arDigits(widget.count)} إعجاب';

    final icon = AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = _controller.value.clamp(0.6, 1.3).toDouble();
        return Transform.scale(scale: scale, child: child);
      },
      child: Icon(
        widget.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        size: widget.vertical ? 27 : 23,
        color: iconColor,
      ),
    );

    if (widget.vertical) {
      return Semantics(
        button: true,
        toggled: widget.isLiked,
        label: semanticLabel,
        child: Tooltip(
          message: widget.isLiked ? 'إلغاء الإعجاب' : 'أعجبني',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                color: Colors.black.withValues(alpha: 0.34),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _handleTap,
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 50,
                    height: 50,
                    child: Center(child: icon),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                compactCount(widget.count),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: countColor,
                  fontWeight: FontWeight.w800,
                  shadows: const [
                    Shadow(color: Color(0x99000000), blurRadius: 8),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      toggled: widget.isLiked,
      label: semanticLabel,
      child: Tooltip(
        message: widget.isLiked ? 'إلغاء الإعجاب' : 'أعجبني',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _handleTap,
            borderRadius: BorderRadius.circular(14),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    icon,
                    const SizedBox(width: 4),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          compactCount(widget.count),
                          maxLines: 1,
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: countColor,
                                    fontWeight: widget.isLiked
                                        ? FontWeight.w800
                                        : FontWeight.w600,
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
