import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/tone_colors.dart';

/// The rounded, tonal icon that identifies a habit.
class HabitGlyph extends StatelessWidget {
  const HabitGlyph({
    super.key,
    required this.habit,
    this.size = 48,
    this.showStatusBadge = false,
    this.completedToday = false,
  });

  final Habit habit;
  final double size;
  final bool showStatusBadge;
  final bool completedToday;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Widget glyph = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: ToneColors.container(scheme, habit.tone),
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      alignment: Alignment.center,
      child: Icon(
        habit.icon,
        size: size * 0.5,
        color: ToneColors.onContainer(scheme, habit.tone),
      ),
    );

    if (!showStatusBadge) {
      return ExcludeSemantics(child: glyph);
    }

    final double badgeSize = size * 0.42;
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            glyph,
            if (completedToday)
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: badgeSize,
                  height: badgeSize,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: scheme.surfaceContainerLow,
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.check_rounded,
                    size: badgeSize * 0.64,
                    color: scheme.onPrimary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
