import 'package:flutter/material.dart';

import '../theme.dart';

class EmojiTile extends StatelessWidget {
  const EmojiTile({
    super.key,
    required this.emoji,
    required this.accent,
    this.size = 56,
  });

  final String emoji;
  final int accent;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: CounterAccent.container(scheme, accent),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Text(
        emoji,
        textScaler: TextScaler.noScaling,
        style: TextStyle(fontSize: size * 0.48, height: 1),
      ),
    );
  }
}
