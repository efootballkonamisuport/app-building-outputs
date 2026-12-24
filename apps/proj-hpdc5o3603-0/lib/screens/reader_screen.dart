import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../state.dart';
import 'celebration_screen.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, required this.book, this.chapterIndex});

  final Book book;
  final int? chapterIndex;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final ScrollController _scroll = ScrollController();
  final ValueNotifier<double> _fractionNotifier = ValueNotifier<double>(0);

  late final LibraryState _state;
  late int _chapterIndex;

  double _chapterFraction = 0;
  double? _restoreFraction;
  bool _restoring = false;
  bool _completedThisSession = false;
  bool _celebrating = false;

  Timer? _saveTimer;
  Timer? _endTimer;

  @override
  void initState() {
    super.initState();
    _state = LibraryScope.read(context);
    final book = widget.book;
    final progress = _state.progressFor(book.id);

    if (widget.chapterIndex != null) {
      _chapterIndex = widget.chapterIndex!.clamp(0, book.chapters.length - 1);
    } else if (progress != null && !progress.finished) {
      _chapterIndex = progress.chapterIndex.clamp(0, book.chapters.length - 1);
      _restoreFraction = progress.scrollFraction.clamp(0.0, 1.0);
      _chapterFraction = _restoreFraction!;
    } else {
      _chapterIndex = 0;
    }

    _fractionNotifier.value = _chapterFraction;
    _scroll.addListener(_onScroll);
    if (_restoreFraction != null && _restoreFraction! > 0.001) {
      _restoring = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _restoreScroll());
    }
  }

  void _restoreScroll() {
    if (!mounted) return;
    final targetFraction = _restoreFraction;
    if (targetFraction != null && _scroll.hasClients) {
      final max = _scroll.position.maxScrollExtent;
      _scroll.jumpTo((targetFraction * max).clamp(0.0, max));
    }
    _restoreFraction = null;
    _restoring = false;
    _chapterFraction = _currentFraction();
    _fractionNotifier.value = _chapterFraction;
  }

  double _currentFraction() {
    if (!_scroll.hasClients) return _chapterFraction;
    final pos = _scroll.position;
    if (pos.maxScrollExtent <= 0) return 0;
    return (pos.pixels / pos.maxScrollExtent).clamp(0.0, 1.0);
  }

  void _onScroll() {
    if (_restoring || !_scroll.hasClients) return;
    final pos = _scroll.position;
    final f = _currentFraction();
    if ((f - _chapterFraction).abs() > 0.002) {
      _chapterFraction = f;
      _fractionNotifier.value = f;
    }

    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 650), _savePosition);

    final isLast = _chapterIndex == widget.book.chapters.length - 1;
    if (isLast &&
        pos.maxScrollExtent > 60 &&
        pos.pixels >= pos.maxScrollExtent - 16) {
      _endTimer?.cancel();
      _endTimer = Timer(const Duration(milliseconds: 1100), () {
        if (!mounted || _completedThisSession || !_scroll.hasClients) return;
        final p = _scroll.position;
        if (_chapterIndex == widget.book.chapters.length - 1 &&
            p.maxScrollExtent > 60 &&
            p.pixels >= p.maxScrollExtent - 16) {
          _completeBook();
        }
      });
    } else {
      _endTimer?.cancel();
    }
  }

  void _savePosition() {
    if (_completedThisSession) return;
    _state.saveReading(widget.book.id, _chapterIndex, _chapterFraction);
  }

  void _goToChapter(int index, {double startFraction = 0}) {
    final book = widget.book;
    final target = index.clamp(0, book.chapters.length - 1);
    _saveTimer?.cancel();
    _endTimer?.cancel();

    if (_scroll.hasClients) {
      _restoring = true;
      _scroll.jumpTo(0);
      _restoring = false;
    }

    setState(() {
      _chapterIndex = target;
      _chapterFraction = startFraction;
      _fractionNotifier.value = startFraction;
    });
    _state.saveReading(book.id, target, startFraction);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _restoring = true;
      final max = _scroll.position.maxScrollExtent;
      _scroll.jumpTo((startFraction * max).clamp(0.0, max));
      _restoring = false;
      _chapterFraction = _currentFraction();
      _fractionNotifier.value = _chapterFraction;
    });
  }

  void _nextChapter() {
    if (_chapterIndex >= widget.book.chapters.length - 1) {
      _completeBook();
      return;
    }
    _goToChapter(_chapterIndex + 1);
  }

  void _previousChapter() {
    if (_chapterIndex > 0) _goToChapter(_chapterIndex - 1);
  }

  Future<void> _completeBook() async {
    if (_celebrating) return;
    _celebrating = true;
    _completedThisSession = true;
    _saveTimer?.cancel();
    _endTimer?.cancel();
    _chapterFraction = 1;
    _fractionNotifier.value = 1;

    HapticFeedback.heavyImpact();
    _state.finishBook(widget.book.id);

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CelebrationScreen(book: widget.book),
      ),
    );

    _celebrating = false;
    if (!mounted) return;
    // The book stays finished in the library; allow celebrating again only if
    // the reader explicitly asks for it.
    _completedThisSession = false;
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _endTimer?.cancel();
    final state = _state;
    final bookId = widget.book.id;
    final chapter = _chapterIndex;
    final fraction = _chapterFraction;
    final completed = _completedThisSession;
    scheduleMicrotask(() {
      if (!completed) state.saveReading(bookId, chapter, fraction);
    });
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _fractionNotifier.dispose();
    super.dispose();
  }

  Color _onAccent(Color accent) {
    return ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
        ? Colors.white
        : const Color(0xFF1A1200);
  }

  void _showChapters() {
    final book = widget.book;
    final state = _state;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.64,
          minChildSize: 0.4,
          maxChildSize: 0.92,
          builder: (context, scrollController) {
            return ListenableBuilder(
              listenable: state,
              builder: (context, _) {
                final theme = Theme.of(context);
                final scheme = theme.colorScheme;
                final progress = state.progressFor(book.id);
                final finished = progress?.finished ?? false;
                final readUpTo = finished ? book.chapters.length : (progress?.chapterIndex ?? 0);

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'فصول «${book.title}»',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${book.chapters.length} فصول',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: book.chapters.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final chapter = book.chapters[i];
                          final done = i < readUpTo;
                          final isCurrent = i == _chapterIndex;
                          return Material(
                            color: isCurrent
                                ? scheme.primaryContainer.withValues(alpha: 0.5)
                                : scheme.surfaceContainer,
                            borderRadius: BorderRadius.circular(14),
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              onTap: () {
                                Navigator.of(sheetContext).pop();
                                if (i != _chapterIndex) _goToChapter(i);
                              },
                              leading: Container(
                                width: 38,
                                height: 38,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: done
                                      ? scheme.primary
                                      : scheme.surfaceContainerHighest,
                                ),
                                child: done
                                    ? Icon(Icons.check_rounded,
                                        size: 20, color: scheme.onPrimary)
                                    : Text(
                                        '${i + 1}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                              ),
                              title: Text(
                                chapter.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                '${chapter.readMinutes} دقائق قراءة${isCurrent ? ' • تقرأ الآن' : ''}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isCurrent ? scheme.primary : null,
                                  fontWeight:
                                      isCurrent ? FontWeight.w700 : FontWeight.w500,
                                ),
                              ),
                              trailing: isCurrent
                                  ? Icon(Icons.menu_book_rounded,
                                      color: scheme.primary)
                                  : null,
                            ),
                          );
                        },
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

  void _showSettings() {
    final state = _state;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: state,
          builder: (context, _) {
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;
            final prefs = state.reader;

            Widget label(String text) => Text(
                  text,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                  ),
                );

            return SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.tune_rounded, color: scheme.primary),
                        const SizedBox(width: 8),
                        Text(
                          'إعدادات القراءة',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        label('حجم الخط'),
                        const Spacer(),
                        Text(
                          '${prefs.fontSize.round()}',
                          style: TextStyle(
                            color: scheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'تصغير الخط',
                          onPressed: prefs.fontSize <= 15
                              ? null
                              : () => state.updateReader(fontSize: prefs.fontSize - 1),
                          icon: const Icon(Icons.text_decrease_rounded),
                        ),
                        Expanded(
                          child: Slider(
                            value: prefs.fontSize.clamp(15, 36),
                            min: 15,
                            max: 36,
                            divisions: 21,
                            label: '${prefs.fontSize.round()}',
                            onChanged: (v) => state.updateReader(fontSize: v),
                          ),
                        ),
                        IconButton.filledTonal(
                          tooltip: 'تكبير الخط',
                          onPressed: prefs.fontSize >= 36
                              ? null
                              : () => state.updateReader(fontSize: prefs.fontSize + 1),
                          icon: const Icon(Icons.text_increase_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    label('نوع الخط'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final option in const [
                          (0, 'افتراضي'),
                          (1, 'نسخي'),
                          (2, 'عصري'),
                        ])
                          ChoiceChip(
                            label: Text(
                              option.$2,
                              style: TextStyle(
                                fontFamily: option.$1 == 1
                                    ? 'serif'
                                    : option.$1 == 2
                                        ? 'sans-serif'
                                        : null,
                              ),
                            ),
                            selected: prefs.fontFamily == option.$1,
                            onSelected: (_) =>
                                state.updateReader(fontFamily: option.$1),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        label('تباعد الأسطر'),
                        const Spacer(),
                        Text(
                          prefs.lineHeight.toStringAsFixed(2),
                          style: TextStyle(
                            color: scheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: prefs.lineHeight.clamp(1.5, 2.5),
                      min: 1.5,
                      max: 2.5,
                      divisions: 10,
                      onChanged: (v) => state.updateReader(lineHeight: v),
                    ),
                    const SizedBox(height: 8),
                    label('لون صفحة القراءة'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < kReaderBackgrounds.length; i++)
                          ChoiceChip(
                            avatar: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: kReaderBackgrounds[i].background,
                                border: Border.all(
                                  color: kReaderBackgrounds[i].foreground
                                      .withValues(alpha: 0.6),
                                ),
                              ),
                            ),
                            label: Text(kReaderBackgrounds[i].label),
                            selected: prefs.background == i,
                            onSelected: (_) =>
                                state.updateReader(background: i),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'تُحفظ إعداداتك تلقائيًا وتنطبق على كل الكتب.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = LibraryScope.of(context);
    final book = widget.book;
    final prefs = state.reader;
    final bgIndex = prefs.background.clamp(0, kReaderBackgrounds.length - 1);
    final bg = kReaderBackgrounds[bgIndex];
    final chapter = book.chapters[_chapterIndex];
    final paragraphs = chapter.content
        .split(RegExp(r'\n\s*\n'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList(growable: false);
    final isPoetry = book.category == 'الشعر';
    final fontFamily = prefs.fontFamilyName;
    final favorite = state.isFavorite(book.id);
    final finished = state.progressFor(book.id)?.finished ?? false;
    final accentText = _onAccent(bg.accent);
    final appTheme = Theme.of(context);

    return Theme(
      data: appTheme.copyWith(
        scaffoldBackgroundColor: bg.background,
        appBarTheme: AppBarTheme(
          backgroundColor: bg.background,
          foregroundColor: bg.foreground,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: bg.accent,
          selectionColor: bg.accent.withValues(alpha: 0.3),
          selectionHandleColor: bg.accent,
        ),
      ),
      child: Scaffold(
        backgroundColor: bg.background,
        appBar: AppBar(
          toolbarHeight: 68,
          leading: BackButton(color: bg.foreground),
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                book.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: bg.foreground,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                chapter.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: bg.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: favorite ? 'إزالة من المفضلة' : 'أضف إلى المفضلة',
              onPressed: () {
                state.toggleFavorite(book.id);
                HapticFeedback.selectionClick();
              },
              icon: Icon(
                favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: favorite ? bg.accent : bg.foreground,
              ),
            ),
            IconButton(
              tooltip: 'الفصول',
              onPressed: _showChapters,
              icon: Icon(Icons.format_list_bulleted_rounded, color: bg.foreground),
            ),
            IconButton(
              tooltip: 'إعدادات القراءة',
              onPressed: _showSettings,
              icon: Icon(Icons.tune_rounded, color: bg.foreground),
            ),
            const SizedBox(width: 2),
          ],
        ),
        body: SingleChildScrollView(
          key: ValueKey<String>('reader-chapter-$_chapterIndex'),
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isPoetry ? 'القصيدة ${_chapterIndex + 1}' : 'الفصل ${_chapterIndex + 1}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: bg.accent,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                chapter.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: bg.foreground,
                  fontSize: prefs.fontSize * 1.32,
                  fontWeight: FontWeight.w800,
                  height: 1.45,
                  fontFamily: fontFamily,
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 28,
                      height: 1.5,
                      color: bg.accent.withValues(alpha: 0.6),
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: bg.accent,
                      ),
                    ),
                    Container(
                      width: 28,
                      height: 1.5,
                      color: bg.accent.withValues(alpha: 0.6),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              for (final paragraph in paragraphs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Text(
                    paragraph,
                    textAlign: isPoetry ? TextAlign.center : TextAlign.start,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      color: bg.foreground,
                      fontSize: isPoetry ? prefs.fontSize * 1.05 : prefs.fontSize,
                      height: isPoetry ? prefs.lineHeight * 0.95 : prefs.lineHeight,
                      fontFamily: fontFamily,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              if (_chapterIndex == book.chapters.length - 1) ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: bg.accent,
                      foregroundColor: accentText,
                    ),
                    onPressed: _completeBook,
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: const Text('أتممت الكتاب'),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  finished
                      ? 'هذا الكتاب في قائمة كتبك المكتملة. يمكنك إعادة القراءة متى شئت.'
                      : 'وصلت إلى الفصل الأخير. أنهِ الكتاب ليُضاف إلى إنجازاتك.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: bg.muted,
                    fontSize: 12.5,
                    height: 1.7,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ] else ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: bg.accent,
                      foregroundColor: accentText,
                    ),
                    onPressed: _nextChapter,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('الفصل التالي'),
                  ),
                ),
                if (_chapterIndex > 0) ...[
                  const SizedBox(height: 4),
                  Center(
                    child: TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: bg.muted),
                      onPressed: _previousChapter,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: const Text('الفصل السابق'),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: bg.background,
            border: Border(
              top: BorderSide(color: bg.foreground.withValues(alpha: 0.08)),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
          child: SafeArea(
            top: false,
            child: ValueListenableBuilder<double>(
              valueListenable: _fractionNotifier,
              builder: (context, fraction, _) {
                final overall = finished
                    ? 1.0
                    : ((_chapterIndex + fraction) / book.chapters.length)
                        .clamp(0.0, 1.0);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          isPoetry
                              ? 'القصيدة ${_chapterIndex + 1} من ${book.chapters.length}'
                              : 'الفصل ${_chapterIndex + 1} من ${book.chapters.length}',
                          style: TextStyle(
                            color: bg.muted,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${(overall * 100).round()}%',
                          style: TextStyle(
                            color: bg.accent,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: overall,
                        minHeight: 4,
                        backgroundColor: bg.foreground.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(bg.accent),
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
