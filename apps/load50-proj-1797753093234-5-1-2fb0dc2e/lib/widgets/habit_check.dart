import 'package:flutter/material.dart';

class HabitCheck extends StatelessWidget {
  const HabitCheck({
    super.key,
    required this.done,
    required this.accent,
    required this.onTap,
    required this.semanticLabel,
  });

  final bool done;
  final Color accent;
  final VoidCallback onTap;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color onAccent =
        ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
            ? Colors.white
            : Colors.black87;

    return Semantics(
      button: true,
      checked: done,
      label: semanticLabel,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? accent : Colors.transparent,
                  border: Border.all(
                    color: done ? accent : scheme.outline,
                    width: 2,
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                    return ScaleTransition(scale: animation, child: child);
                  },
                  child: done
                      ? Icon(
                          Icons.check_rounded,
                          key: const ValueKey<String>('done'),
                          size: 20,
                          color: onAccent,
                        )
                      : const SizedBox.shrink(
                          key: ValueKey<String>('empty'),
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
