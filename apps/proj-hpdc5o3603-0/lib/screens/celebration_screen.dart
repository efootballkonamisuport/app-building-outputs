import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../widgets/covers.dart';

/// Shown when the reader reaches the end of a book.
class CelebrationScreen extends StatefulWidget {
  const CelebrationScreen({super.key, required this.book});

  final Book book;

  @override
  State<CelebrationScreen> createState() => _CelebrationScreenState();
}

class _CelebrationScreenState extends State<CelebrationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final state = LibraryScope.read(context);
    final palette = coverPalette(book.palette);
    final completedCount = state.completedBooks.length;

    return Scaffold(
      backgroundColor: const Color(0xFF07060B),
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.35),
                  radius: 1.0,
                  colors: [
                    palette.top.withValues(alpha: 0.38),
                    const Color(0x00000000),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: _ConfettiPainter(
                    progress: _controller.value,
                    colors: [
                      const Color(0xFFF0C375),
                      const Color(0xFFFF8FA8),
                      const Color(0xFF7ED9C8),
                      const Color(0xFFB79CFF),
                      const Color(0xFFFFE9BE),
                      palette.accent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.3, end: 1.0),
                      duration: const Duration(milliseconds: 950),
                      curve: Curves.elasticOut,
                      builder: (context, value, child) =>
                          Transform.scale(scale: value, child: child),
                      child: Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFF8DA95), Color(0xFFC88628)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFE8B45C).withValues(alpha: 0.4),
                              blurRadius: 34,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.emoji_events_rounded,
                          size: 60,
                          color: Color(0xFF2A1D00),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'أحسنت! أتممت الكتاب',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFF7F0E2),
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'لقد أضفت «${book.title}» إلى قائمة كتبك المكتملة. صفحةً بعد صفحة، وصلتَ إلى النهاية.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFC9C2B6),
                        fontSize: 15.5,
                        height: 1.8,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 22),
                    BookCover(
                      title: book.title,
                      author: book.author,
                      paletteIndex: book.palette,
                      category: book.category,
                      width: 124,
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        _StatPill(
                          icon: Icons.menu_book_rounded,
                          label: '${book.chapters.length} فصول',
                        ),
                        _StatPill(
                          icon: Icons.notes_rounded,
                          label: '${book.words} كلمة',
                        ),
                        _StatPill(
                          icon: Icons.schedule_rounded,
                          label: '${book.readMinutes} دقيقة',
                        ),
                        _StatPill(
                          icon: Icons.workspace_premium_rounded,
                          label: '$completedCount كتب مكتملة',
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFF0C375),
                          foregroundColor: const Color(0xFF2A1D00),
                        ),
                        onPressed: () => Navigator.of(context)
                            .popUntil((route) => route.isFirst),
                        icon: const Icon(Icons.home_rounded),
                        label: const Text('العودة إلى الرئيسية'),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFE8DCC4),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('البقاء في الكتاب'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: const Color(0xFFF0C375)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFEDE4D3),
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.progress, required this.colors});

  final double progress;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || colors.isEmpty) return;
    final rnd = math.Random(20260607);
    const count = 96;
    for (var i = 0; i < count; i++) {
      final x0 = rnd.nextDouble() * size.width;
      final delay = rnd.nextDouble() * 0.32;
      final speed = 0.55 + rnd.nextDouble() * 0.65;
      final drift = (rnd.nextDouble() - 0.5) * 130;
      final rotSpeed = (rnd.nextDouble() - 0.5) * 14;
      final sizeFactor = 0.55 + rnd.nextDouble();
      final shapeKind = rnd.nextInt(3);
      final color = colors[rnd.nextInt(colors.length)];

      final t = ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (t <= 0) continue;

      final eased = Curves.easeOutCubic.transform(t);
      final y = -30 + eased * (size.height + 70) * speed;
      final x = x0 + drift * eased;
      final fade = 1 - Curves.easeIn.transform(((t - 0.72) / 0.28).clamp(0.0, 1.0));
      if (fade <= 0) continue;

      final paint = Paint()..color = color.withValues(alpha: fade);
      final w = 7.5 * sizeFactor;
      final h = 12.0 * sizeFactor;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotSpeed * t);
      if (shapeKind == 0) {
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: w, height: h),
          paint,
        );
      } else if (shapeKind == 1) {
        canvas.drawCircle(Offset.zero, w * 0.55, paint);
      } else {
        final path = Path()
          ..moveTo(0, -h / 2)
          ..lineTo(w / 2, h / 2)
          ..lineTo(-w / 2, h / 2)
          ..close();
        canvas.drawPath(path, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
