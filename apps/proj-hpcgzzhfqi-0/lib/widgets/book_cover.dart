import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/book.dart';

class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.book,
    this.borderRadius = 16,
    this.showSpine = true,
  });

  final Book book;
  final double borderRadius;
  final bool showSpine;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'غلاف كتاب ${book.title}',
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [book.coverStart, book.coverEnd],
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = constraints.maxHeight;
                final shortest = math.min(width, height);
                final glyphBox = shortest * 0.46;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    PositionedDirectional(
                      top: -width * 0.34,
                      end: -width * 0.28,
                      child: Container(
                        width: width * 0.95,
                        height: width * 0.95,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      bottom: -width * 0.3,
                      start: -width * 0.24,
                      child: Container(
                        width: width * 0.8,
                        height: width * 0.8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withValues(alpha: 0.14),
                        ),
                      ),
                    ),
                    if (showSpine && width > 34)
                      PositionedDirectional(
                        start: 0,
                        top: 0,
                        bottom: 0,
                        child: Container(
                          width: math.max(4, width * 0.052),
                          color: Colors.black.withValues(alpha: 0.2),
                        ),
                      ),
                    Center(
                      child: Container(
                        width: glyphBox,
                        height: glyphBox,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(glyphBox * 0.3),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.22),
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          book.icon,
                          size: glyphBox * 0.58,
                          color: const Color(0xFFFFF8EA),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      start: width * 0.14,
                      end: width * 0.14,
                      bottom: height * 0.085,
                      child: Container(
                        height: math.max(2, shortest * 0.012),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF6D69B).withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class BookCoverStatus extends StatelessWidget {
  const BookCoverStatus({
    super.key,
    required this.book,
    required this.downloaded,
    required this.downloading,
    this.downloadProgress = 0,
    this.borderRadius = 16,
    this.showSpine = true,
  });

  final Book book;
  final bool downloaded;
  final bool downloading;
  final double downloadProgress;
  final double borderRadius;
  final bool showSpine;

  @override
  Widget build(BuildContext context) {
    if (!downloaded && !downloading) {
      return BookCover(
        book: book,
        borderRadius: borderRadius,
        showSpine: showSpine,
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        BookCover(book: book, borderRadius: borderRadius, showSpine: showSpine),
        PositionedDirectional(
          top: 8,
          end: 8,
          child: ExcludeSemantics(
            child: Builder(
              builder: (context) {
                const diameter = 30.0;
                if (downloading) {
                  return Container(
                    width: diameter,
                    height: diameter,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xCC0B1F1A),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: CircularProgressIndicator(
                      value: downloadProgress.clamp(0.0, 1.0),
                      strokeWidth: 2.4,
                      color: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.25),
                    ),
                  );
                }
                return Container(
                  width: diameter,
                  height: diameter,
                  decoration: BoxDecoration(
                    color: const Color(0xCC0B1F1A),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: const Icon(
                    Icons.offline_pin_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
