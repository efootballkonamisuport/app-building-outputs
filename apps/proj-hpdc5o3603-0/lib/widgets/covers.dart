import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

class CoverPalette {
  const CoverPalette(this.top, this.bottom, this.accent);
  final Color top;
  final Color bottom;
  final Color accent;
}

const List<CoverPalette> kCoverPalettes = [
  CoverPalette(Color(0xFF8E2F26), Color(0xFF2A0B08), Color(0xFFF5D29A)),
  CoverPalette(Color(0xFF0F5C6B), Color(0xFF05222B), Color(0xFF9FE7DD)),
  CoverPalette(Color(0xFF5B3E9E), Color(0xFF1C1138), Color(0xFFE3D0FF)),
  CoverPalette(Color(0xFFB0691B), Color(0xFF351A04), Color(0xFFFFE0A6)),
  CoverPalette(Color(0xFF1E6B46), Color(0xFF082418), Color(0xFFB9F0CE)),
  CoverPalette(Color(0xFFA63A5B), Color(0xFF3B0F1E), Color(0xFFFFD0DC)),
  CoverPalette(Color(0xFF2F4D89), Color(0xFF0E1930), Color(0xFFC5D8FF)),
  CoverPalette(Color(0xFF6F6E1F), Color(0xFF22220A), Color(0xFFF3EFA0)),
  CoverPalette(Color(0xFF7A3B7E), Color(0xFF2A0F2C), Color(0xFFF4C9F7)),
  CoverPalette(Color(0xFF0E6A72), Color(0xFF042427), Color(0xFFFFD79A)),
  CoverPalette(Color(0xFF9A4A12), Color(0xFF2E1404), Color(0xFFB7E4FF)),
  CoverPalette(Color(0xFF3D4C6B), Color(0xFF121826), Color(0xFFF4D7A1)),
  CoverPalette(Color(0xFF7B2F52), Color(0xFF280C1B), Color(0xFFBEE9FF)),
  CoverPalette(Color(0xFF355E3B), Color(0xFF0F1E12), Color(0xFFFFE7A8)),
];

CoverPalette coverPalette(int index) =>
    kCoverPalettes[index % kCoverPalettes.length];

class _CoverOrnamentPainter extends CustomPainter {
  const _CoverOrnamentPainter({required this.accent, required this.seed});

  final Color accent;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, w * 0.012)
      ..color = accent.withValues(alpha: 0.26);

    canvas.drawCircle(Offset(w * 0.96, size.height * 0.06), w * 0.46, stroke);
    canvas.drawCircle(Offset(w * 0.04, size.height * 0.98), w * 0.36, stroke);

    final fill = Paint()
      ..style = PaintingStyle.fill
      ..color = accent.withValues(alpha: 0.12);
    final jitter = (seed % 5) * 0.03;
    canvas.drawCircle(
      Offset(w * (0.78 - jitter), size.height * (0.56 + jitter)),
      w * 0.24,
      fill,
    );

    final line = Paint()
      ..color = accent.withValues(alpha: 0.2)
      ..strokeWidth = math.max(1.0, w * 0.01);
    for (var i = 0; i < 3; i++) {
      final y = size.height * (0.72 + i * 0.045);
      canvas.drawLine(
        Offset(w * 0.6, y),
        Offset(w * 0.9, y - w * 0.08),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CoverOrnamentPainter oldDelegate) =>
      oldDelegate.accent != accent || oldDelegate.seed != seed;
}

/// A generated, colorful book cover. No bundled images are needed.
class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.title,
    required this.author,
    required this.paletteIndex,
    this.category = '',
    this.width = 128,
    this.showShadow = true,
  });

  final String title;
  final String author;
  final int paletteIndex;
  final String category;
  final double width;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final palette = coverPalette(paletteIndex);
    final height = width * 1.45;
    final radius = width * 0.075 + 6;
    final compact = width < 96;

    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: showShadow
              ? [
                  BoxShadow(
                    color: palette.top.withValues(alpha: 0.38),
                    blurRadius: width * 0.14,
                    offset: Offset(0, width * 0.05),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [palette.top, palette.bottom],
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _CoverOrnamentPainter(
                    accent: palette.accent,
                    seed: paletteIndex,
                  ),
                ),
                Positioned(
                  top: 0,
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: math.max(4, width * 0.055),
                    color: Colors.black.withValues(alpha: 0.3),
                  ),
                ),
                Positioned(
                  top: 0,
                  bottom: 0,
                  right: math.max(4, width * 0.055),
                  child: Container(
                    width: 1.2,
                    color: palette.accent.withValues(alpha: 0.4),
                  ),
                ),
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.0,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      width * 0.12,
                      width * 0.11,
                      width * 0.16,
                      width * 0.11,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!compact)
                          Container(
                            width: width * 0.22,
                            height: width * 0.22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black.withValues(alpha: 0.24),
                              border: Border.all(
                                color: palette.accent.withValues(alpha: 0.5),
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              category.isEmpty
                                  ? Icons.menu_book_rounded
                                  : iconForCategory(category),
                              size: width * 0.115,
                              color: palette.accent,
                            ),
                          ),
                        const Spacer(),
                        Text(
                          title,
                          maxLines: compact ? 4 : 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFFFFF8EC),
                            fontSize: compact ? width * 0.145 : width * 0.125,
                            fontWeight: FontWeight.w800,
                            height: 1.3,
                            shadows: const [
                              Shadow(
                                color: Color(0x66000000),
                                blurRadius: 4,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: width * 0.05),
                        Container(
                          width: width * 0.2,
                          height: math.max(2, width * 0.02),
                          decoration: BoxDecoration(
                            color: palette.accent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        if (!compact) ...[
                          SizedBox(height: width * 0.055),
                          Text(
                            author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.86),
                              fontSize: width * 0.07,
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Square gradient artwork for a podcast.
class PodcastArt extends StatelessWidget {
  const PodcastArt({
    super.key,
    required this.paletteIndex,
    this.size = 88,
    this.icon = Icons.podcasts_rounded,
    this.label,
  });

  final int paletteIndex;
  final double size;
  final IconData icon;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final palette = coverPalette(paletteIndex + 2);
    final radius = size * 0.24;
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [palette.top, palette.bottom],
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(
            children: [
              Positioned(
                top: -size * 0.2,
                right: -size * 0.18,
                child: Container(
                  width: size * 0.7,
                  height: size * 0.7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.accent.withValues(alpha: 0.16),
                  ),
                ),
              ),
              Positioned(
                bottom: -size * 0.24,
                left: -size * 0.2,
                child: Container(
                  width: size * 0.66,
                  height: size * 0.66,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: palette.accent.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              Center(
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.0,
                  child: label == null
                      ? Icon(icon, color: palette.accent, size: size * 0.42)
                      : Padding(
                          padding: EdgeInsets.all(size * 0.14),
                          child: Text(
                            label!,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: const Color(0xFFFFF8EC),
                              fontWeight: FontWeight.w800,
                              fontSize: size * 0.16,
                              height: 1.25,
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
