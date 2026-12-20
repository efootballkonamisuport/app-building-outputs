import 'package:flutter/material.dart';

/// Static skeleton block used while the checklist warms up.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height = 16,
    this.radius = 12,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Loading placeholder for the daily checklist.
class TodaySkeleton extends StatelessWidget {
  const TodaySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SkeletonBox(width: 180, height: 14),
        const SizedBox(height: 12),
        const SkeletonBox(width: 240, height: 28),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            children: <Widget>[
              SkeletonBox(width: 132, height: 132, radius: 66),
              SizedBox(height: 16),
              SkeletonBox(width: 190, height: 18),
              SizedBox(height: 8),
              SkeletonBox(width: 240, height: 14),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SkeletonBox(width: 150, height: 20),
        const SizedBox(height: 12),
        for (var i = 0; i < 4; i++) ...<Widget>[
          const SkeletonBox(height: 78, radius: 18),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
