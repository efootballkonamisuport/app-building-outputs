import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/book.dart';
import '../state/library_controller.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key, required this.controller, required this.book});

  final LibraryController controller;
  final Book book;

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  late final ScrollController _scrollController;
  late final ValueNotifier<double> _progress;
  double _fontSize = 19;
  double _lineHeight = 1.9;
  bool _restored = false;

  @override
  void initState() {
    super.initState();
    final saved = widget.controller.readingProgressFor(widget.book.id);
    _progress = ValueNotifier<double>(saved >= 0.995 ? 0 : saved);
    _scrollController = ScrollController()..addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _restorePosition());
  }

  void _restorePosition() {
    if (!mounted || _restored || !_scrollController.hasClients) {
      return;
    }
    _restored = true;
    final initial = _progress.value;
    if (initial <= 0.01) {
      return;
    }
    final maxExtent = _scrollController.position.maxScrollExtent;
    if (maxExtent <= 0) {
      return;
    }
    _scrollController.jumpTo(
      (maxExtent * initial).clamp(0.0, maxExtent).toDouble(),
    );
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    final position = _scrollController.position;
    final maxExtent = position.maxScrollExtent;
    final value = maxExtent <= 0
        ? 1.0
        : (position.pixels / maxExtent).clamp(0.0, 1.0).toDouble();
    final current = _progress.value;
    final reachedEnd = value >= 0.995 && current < 0.995;
    final atStart = value <= 0.001 && current > 0.001;
    if ((value - current).abs() < 0.015 && !reachedEnd && !atStart) {
      return;
    }
    _progress.value = value;
    widget.controller.updateReadingProgress(widget.book.id, value);
  }

  void _finish() {
    HapticFeedback.lightImpact();
    _progress.value = 1;
    widget.controller.updateReadingProgress(widget.book.id, 1);
    Navigator.of(context).maybePop();
  }

  Future<void> _openSettings(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFF141414),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.64,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          snap: true,
          snapSizes: const [0.64, 0.92],
          builder: (context, scrollController) {
            return StatefulBuilder(
              builder: (context, setSheetState) {
                final scheme = Theme.of(context).colorScheme;
                final textTheme = Theme.of(context).textTheme;
                void apply(VoidCallback change) {
                  change();
                  if (mounted) {
                    setState(() {});
                  }
                  setSheetState(() {});
                }

                return ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  children: [
                    Text(
                      'إعدادات القراءة',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'اختر ما يريح عينيك، وسيظهر أثره على النص فورًا.',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'حجم النص',
                            style: textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        Text(
                          arNum(_fontSize.round()),
                          style: textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _fontSize,
                      min: 16,
                      max: 28,
                      divisions: 12,
                      label: arNum(_fontSize.round()),
                      onChanged: (value) {
                        apply(() => _fontSize = value);
                      },
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'تباعد الأسطر',
                            style: textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        Text(
                          arDecimal(_lineHeight),
                          style: textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _lineHeight,
                      min: 1.6,
                      max: 2.4,
                      divisions: 8,
                      label: arDecimal(_lineHeight),
                      onChanged: (value) {
                        apply(() => _lineHeight = value);
                      },
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Text(
                        'القراءة نور يوسّع الأفق، والنص الجيد يبقى أثره بعد أن تُطوى الصفحة.',
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontSize: _fontSize,
                          height: _lineHeight,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          apply(() {
                            _fontSize = 19;
                            _lineHeight = 1.9;
                          });
                        },
                        icon: const Icon(Icons.restart_alt_rounded),
                        label: const Text('إعادة الضبط'),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.reader(),
      child: Builder(
        builder: (context) {
          final scheme = Theme.of(context).colorScheme;
          return Scaffold(
            backgroundColor: AppTheme.readerBackground,
            appBar: AppBar(
              backgroundColor: AppTheme.readerBackground,
              surfaceTintColor: Colors.transparent,
              scrolledUnderElevation: 0,
              leading: const BackButton(),
              title: Text(
                widget.book.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              actions: [
                IconButton(
                  tooltip: 'إعدادات القراءة',
                  icon: const Icon(Icons.text_fields_rounded),
                  onPressed: () => _openSettings(context),
                ),
                const SizedBox(width: 4),
              ],
            ),
            body: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 700),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 36),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SelectionArea(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.book.genre,
                                    style: TextStyle(
                                      color: scheme.primary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    widget.book.title,
                                    style: TextStyle(
                                      color: scheme.onSurface,
                                      fontSize: _fontSize + 14,
                                      fontWeight: FontWeight.w800,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    widget.book.author,
                                    style: TextStyle(
                                      color: scheme.onSurfaceVariant,
                                      fontSize: _fontSize - 4,
                                      fontWeight: FontWeight.w500,
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  Container(
                                    height: 1,
                                    color: scheme.outlineVariant,
                                  ),
                                  const SizedBox(height: 28),
                                  ..._buildChapters(scheme),
                                ],
                              ),
                            ),
                            const SizedBox(height: 28),
                            _EndFooter(onFinish: _finish),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: _ReaderProgressBar(progress: _progress),
          );
        },
      ),
    );
  }

  List<Widget> _buildChapters(ColorScheme scheme) {
    final widgets = <Widget>[];
    final chapters = widget.book.chapters;
    for (var chapterIndex = 0;
        chapterIndex < chapters.length;
        chapterIndex++) {
      final chapter = chapters[chapterIndex];
      if (chapterIndex > 0) {
        widgets.add(const SizedBox(height: 34));
      }
      widgets.add(
        Row(
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: scheme.primary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'الفصل ${chapterOrdinal(chapterIndex + 1)}',
              style: TextStyle(
                color: scheme.primary,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
          ],
        ),
      );
      widgets.add(const SizedBox(height: 8));
      widgets.add(
        Text(
          chapter.title,
          style: TextStyle(
            color: scheme.onSurface,
            fontSize: _fontSize + 6,
            fontWeight: FontWeight.w700,
            height: 1.45,
          ),
        ),
      );
      widgets.add(const SizedBox(height: 16));
      for (final paragraph in chapter.paragraphs) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Text(
              paragraph,
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: _fontSize,
                height: _lineHeight,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        );
      }
    }
    return widgets;
  }
}

class _EndFooter extends StatelessWidget {
  const _EndFooter({required this.onFinish});

  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _OrnamentLine(color: scheme.outlineVariant),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Icon(
                Icons.auto_stories_rounded,
                color: scheme.primary,
                size: 22,
              ),
            ),
            _OrnamentLine(color: scheme.outlineVariant),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'نهاية المقتطف',
          style: TextStyle(
            color: scheme.onSurface,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'يمكنك حفظ الكتاب دون إنترنت، أو اختيار قراءة أخرى من المكتبة.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: scheme.onSurfaceVariant,
            fontSize: 13.5,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: onFinish,
          icon: const Icon(Icons.check_rounded),
          label: const Text('إتمام القراءة'),
        ),
      ],
    );
  }
}

class _OrnamentLine extends StatelessWidget {
  const _OrnamentLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 1,
      color: color,
    );
  }
}

class _ReaderProgressBar extends StatelessWidget {
  const _ReaderProgressBar({required this.progress});

  final ValueListenable<double> progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: ValueListenableBuilder<double>(
          valueListenable: progress,
          builder: (context, value, child) {
            final safeValue = value.clamp(0.0, 1.0).toDouble();
            return Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: safeValue,
                      minHeight: 4,
                      backgroundColor: const Color(0xFF2A2A2A),
                      color: scheme.primary,
                      semanticsLabel: 'تقدم القراءة',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  arPercent(safeValue),
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
