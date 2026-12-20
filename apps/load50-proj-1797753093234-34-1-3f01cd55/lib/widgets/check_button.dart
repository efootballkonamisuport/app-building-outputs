import 'package:flutter/material.dart';

import '../theme.dart';

/// Round check indicator used at the end of a habit row.
class CheckButton extends StatelessWidget {
  const CheckButton({super.key, required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? scheme.success : Colors.transparent,
        border: Border.all(
          color: done ? scheme.success : scheme.outline,
          width: 2,
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: done
            ? Icon(
                Icons.check_rounded,
                key: const ValueKey<bool>(true),
                size: 28,
                color: scheme.onSuccess,
              )
            : const SizedBox.shrink(key: ValueKey<bool>(false)),
      ),
    );
  }
}
