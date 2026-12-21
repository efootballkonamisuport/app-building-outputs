import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitEmojiTile extends StatelessWidget {
  const HabitEmojiTile({
    super.key,
    required this.habit,
    this.size = 44,
  });

  final Habit habit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tone = toneForIndex(habit.toneIndex);
    final brightness = Theme.of(context).brightness;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tone.surfaceFor(brightness),
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
        child: MediaQuery.withNoTextScaling(
          child: Text(
            habit.emoji,
            style: TextStyle(fontSize: size * 0.52, height: 1),
          ),
        ),
      ),
    );
  }
}

class HabitCheckButton extends StatelessWidget {
  const HabitCheckButton({
    super.key,
    required this.habit,
    required this.done,
    required this.onPressed,
  });

  final Habit habit;
  final bool done;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.habitPalette;
    final label = done ? 'Mark ${habit.name} as not done' : 'Mark ${habit.name} as done';

    return Semantics(
      button: true,
      toggled: done,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: done ? 'Mark as not done' : 'Mark as done',
        excludeFromSemantics: true,
        child: InkResponse(
          onTap: () {
            if (done) {
              HapticFeedback.selectionClick();
            } else {
              HapticFeedback.mediumImpact();
            }
            onPressed();
          },
          radius: 26,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? palette.success : Colors.transparent,
                  border: Border.all(
                    color: done ? palette.success : scheme.outline,
                    width: 2,
                  ),
                ),
                child: AnimatedScale(
                  scale: done ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutBack,
                  child: Icon(
                    Icons.check_rounded,
                    size: 21,
                    color: palette.onSuccess,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 34, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.add_rounded),
            label: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
