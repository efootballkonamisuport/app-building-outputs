import 'package:flutter/material.dart';

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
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
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class ChecklistSkeleton extends StatelessWidget {
  const ChecklistSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: <Widget>[
        const SkeletonBox(width: 160, height: 14),
        const SizedBox(height: 16),
        const SkeletonBox(height: 168, radius: 20),
        const SizedBox(height: 24),
        const SkeletonBox(width: 180, height: 20),
        const SizedBox(height: 12),
        for (var i = 0; i < 4; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: SkeletonBox(height: 76, radius: 16),
          ),
      ],
    );
  }
}

class InsightsSkeleton extends StatelessWidget {
  const InsightsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: <Widget>[
        const SkeletonBox(width: 180, height: 20),
        const SizedBox(height: 16),
        Row(
          children: const <Widget>[
            Expanded(child: SkeletonBox(height: 116, radius: 20)),
            SizedBox(width: 12),
            Expanded(child: SkeletonBox(height: 116, radius: 20)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: const <Widget>[
            Expanded(child: SkeletonBox(height: 116, radius: 20)),
            SizedBox(width: 12),
            Expanded(child: SkeletonBox(height: 116, radius: 20)),
          ],
        ),
        const SizedBox(height: 24),
        const SkeletonBox(width: 160, height: 20),
        const SizedBox(height: 16),
        const SkeletonBox(height: 180, radius: 20),
      ],
    );
  }
}
