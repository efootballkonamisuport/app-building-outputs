import 'package:flutter/material.dart';

import 'models.dart';

Color successColor(ColorScheme scheme) => scheme.brightness == Brightness.light
    ? const Color(0xFF176B3A)
    : const Color(0xFF7ADB9B);

Color successContainerColor(ColorScheme scheme) =>
    scheme.brightness == Brightness.light
        ? const Color(0xFFD6F5E0)
        : const Color(0xFF0D3A21);

Color onSuccessContainerColor(ColorScheme scheme) =>
    scheme.brightness == Brightness.light
        ? const Color(0xFF07351B)
        : const Color(0xFFB9F5CE);

Color toneContainerColor(ColorScheme scheme, HabitTone tone) {
  return switch (tone) {
    HabitTone.primary => scheme.primaryContainer,
    HabitTone.secondary => scheme.secondaryContainer,
    HabitTone.tertiary => scheme.tertiaryContainer,
  };
}

Color toneOnContainerColor(ColorScheme scheme, HabitTone tone) {
  return switch (tone) {
    HabitTone.primary => scheme.onPrimaryContainer,
    HabitTone.secondary => scheme.onSecondaryContainer,
    HabitTone.tertiary => scheme.onTertiaryContainer,
  };
}

BoxDecoration appCardDecoration(
  ColorScheme scheme, {
  Color? color,
  double radius = 20,
  bool outlined = true,
}) {
  return BoxDecoration(
    color: color ?? scheme.surfaceContainerLow,
    borderRadius: BorderRadius.circular(radius),
    border: outlined
        ? Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55))
        : null,
  );
}

class HabitIconBadge extends StatelessWidget {
  const HabitIconBadge({
    super.key,
    required this.icon,
    required this.tone,
    this.size = 48,
  });

  final HabitIcon icon;
  final HabitTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: toneContainerColor(scheme, tone),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon.iconData,
        size: size * 0.5,
        color: toneOnContainerColor(scheme, tone),
      ),
    );
  }
}

class InfoPill extends StatelessWidget {
  const InfoPill({
    super.key,
    required this.icon,
    required this.label,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color foreground =
        highlighted ? onSuccessContainerColor(scheme) : scheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: highlighted
            ? successContainerColor(scheme)
            : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Container(
      decoration: appCardDecoration(scheme),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        children: <Widget>[
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 42,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.45,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          action,
        ],
      ),
    );
  }
}

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
}) async {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  final bool? result = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        scrollable: true,
        icon: Icon(
          destructive ? Icons.delete_outline_rounded : Icons.restore_rounded,
          color: destructive ? scheme.error : scheme.primary,
        ),
        title: Text(title, textAlign: TextAlign.center),
        content: Text(message, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  )
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
