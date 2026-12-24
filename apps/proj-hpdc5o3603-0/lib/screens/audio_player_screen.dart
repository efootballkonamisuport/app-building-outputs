import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../state.dart';
import '../widgets/covers.dart';

class AudioPlayerScreen extends StatefulWidget {
  const AudioPlayerScreen({
    super.key,
    this.book,
    this.podcast,
    this.episode,
  }) : assert(book != null || (podcast != null && episode != null));

  final Book? book;
  final Podcast? podcast;
  final PodcastEpisode? episode;

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioTrack {
  const _AudioTrack({
    required this.title,
    required this.subtitle,
    required this.seconds,
  });

  final String title;
  final String subtitle;
  final int seconds;
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  static const List<double> _speeds = [1.0, 1.25, 1.5, 2.0];

  late final LibraryState _state;
  late final List<_AudioTrack> _tracks;
  late int _trackIndex;
  late double _position;
  double _speed = 1.0;
  bool _playing = false;
  bool _completed = false;
  double _saveAccumulator = 0;
  Timer? _timer;

  bool get _isPodcast => widget.book == null;

  @override
  void initState() {
    super.initState();
    _state = LibraryScope.read(context);

    if (widget.book != null) {
      final book = widget.book!;
      final durations = book.audioTrackSeconds;
      _tracks = [
        for (var i = 0; i < book.chapters.length; i++)
          _AudioTrack(
            title: book.chapters[i].title,
            subtitle: 'الفصل ${i + 1} من ${book.chapters.length}',
            seconds: i < durations.length ? durations[i] : 60,
          ),
      ];
      final saved = _state.audioProgressFor(book.id);
      _trackIndex = saved == null
          ? 0
          : saved.trackIndex.clamp(0, math.max(0, _tracks.length - 1));
      final trackSeconds = _tracks[_trackIndex].seconds.toDouble();
      _position = saved == null
          ? 0
          : saved.positionSeconds.clamp(0.0, trackSeconds);
      if (trackSeconds > 0 && _position >= trackSeconds - 1) _position = 0;
    } else {
      final episode = widget.episode!;
      final podcast = widget.podcast!;
      _tracks = [
        _AudioTrack(
          title: episode.title,
          subtitle: podcast.title,
          seconds: episode.minutes * 60,
        ),
      ];
      _trackIndex = 0;
      final saved = _state.episodeProgressFor(episode.id);
      final total = (episode.minutes * 60).toDouble();
      _position = saved == null ? 0 : saved.positionSeconds.clamp(0.0, total);
      if (total > 0 && _position >= total - 1) _position = 0;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _togglePlay();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    final state = _state;
    final bookId = widget.book?.id;
    final episodeId = widget.episode?.id;
    final track = _trackIndex;
    final position = _position;
    scheduleMicrotask(() {
      if (bookId != null) {
        state.saveAudioProgress(bookId, track, position);
      } else if (episodeId != null) {
        state.saveEpisodeProgress(episodeId, position);
      }
    });
    super.dispose();
  }

  void _saveNow() {
    if (widget.book != null) {
      _state.saveAudioProgress(widget.book!.id, _trackIndex, _position);
    } else if (widget.episode != null) {
      _state.saveEpisodeProgress(widget.episode!.id, _position);
    }
  }

  void _togglePlay() {
    if (_playing) {
      _timer?.cancel();
      setState(() => _playing = false);
      _saveNow();
      return;
    }
    if (_completed) {
      _completed = false;
      _position = 0;
    }
    HapticFeedback.lightImpact();
    setState(() => _playing = true);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 200), _onTick);
  }

  void _onTick(Timer timer) {
    if (!_playing) return;
    final track = _tracks[_trackIndex];
    final duration = track.seconds.toDouble();
    final elapsed = 0.2 * _speed;
    _saveAccumulator += elapsed;

    var next = _position + elapsed;
    if (next >= duration) {
      if (_trackIndex < _tracks.length - 1) {
        _trackIndex += 1;
        _position = 0;
        _completed = false;
        _saveAccumulator = 0;
        _saveNow();
        HapticFeedback.selectionClick();
        setState(() {});
        return;
      }
      next = duration;
      _position = next;
      _playing = false;
      timer.cancel();
      _saveAccumulator = 0;
      _finishPlayback();
      setState(() {});
      return;
    }

    if (_saveAccumulator >= 1.5) {
      _saveAccumulator = 0;
      _saveNow();
    }
    setState(() => _position = next);
  }

  void _finishPlayback() {
    _completed = true;
    if (_isPodcast) {
      _state.completeEpisode(widget.episode!.id);
      _state.saveEpisodeProgress(widget.episode!.id, _position);
    } else {
      _saveNow();
    }
    HapticFeedback.mediumImpact();
  }

  void _seek(double value) {
    final duration = _tracks[_trackIndex].seconds.toDouble();
    setState(() {
      _position = value.clamp(0.0, duration);
      _completed = false;
    });
  }

  void _skip(double delta) {
    _seek(_position + delta);
    _saveNow();
    HapticFeedback.selectionClick();
  }

  void _changeTrack(int index) {
    if (index < 0 || index >= _tracks.length) return;
    setState(() {
      _trackIndex = index;
      _position = 0;
      _completed = false;
    });
    _saveNow();
  }

  void _cycleSpeed() {
    final nextIndex = (_speeds.indexOf(_speed) + 1) % _speeds.length;
    setState(() => _speed = _speeds[nextIndex]);
    HapticFeedback.selectionClick();
  }

  String _fmt(double seconds) {
    final total = seconds.isFinite ? seconds.floor().clamp(0, 359999) : 0;
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    String two(int v) => v.toString().padLeft(2, '0');
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }

  void _showQueue() {
    final book = widget.book;
    if (book == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.62,
          minChildSize: 0.4,
          maxChildSize: 0.92,
          builder: (context, scrollController) {
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'فصول الكتاب الصوتي',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      Text(
                        '${_tracks.length} فصول',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: _tracks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final track = _tracks[i];
                      final isCurrent = i == _trackIndex;
                      return Material(
                        color: isCurrent
                            ? scheme.primaryContainer.withValues(alpha: 0.5)
                            : scheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(14),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            _changeTrack(i);
                            if (!_playing) _togglePlay();
                          },
                          leading: Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isCurrent
                                  ? scheme.primary
                                  : scheme.surfaceContainerHighest,
                            ),
                            child: Icon(
                              isCurrent
                                  ? Icons.graphic_eq_rounded
                                  : Icons.play_arrow_rounded,
                              size: 20,
                              color: isCurrent
                                  ? scheme.onPrimary
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                          title: Text(
                            track.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            track.subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isCurrent ? scheme.primary : null,
                              fontWeight:
                                  isCurrent ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          trailing: Text(
                            _fmt(track.seconds.toDouble()),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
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
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final book = widget.book;
    final podcast = widget.podcast;
    final episode = widget.episode;
    final track = _tracks[_trackIndex];
    final duration = track.seconds.toDouble();
    final progressFraction =
        duration <= 0 ? 0.0 : (_position / duration).clamp(0.0, 1.0);

    final title = book?.title ?? episode!.title;
    final subtitle = book != null
        ? '${book.author} • بصوت ${book.narrator ?? 'راوٍ'}'
        : '${podcast!.title} • ${podcast.host}';
    final trackLine = book != null ? '${track.subtitle}: ${track.title}' : track.subtitle;

    return Scaffold(
      appBar: AppBar(
        title: Text(book != null ? 'الكتاب الصوتي' : 'بودكاست'),
        actions: [
          if (book != null)
            IconButton(
              tooltip: 'قائمة الفصول',
              onPressed: _showQueue,
              icon: const Icon(Icons.queue_music_rounded),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Center(
              child: book != null
                  ? BookCover(
                      title: book.title,
                      author: book.author,
                      paletteIndex: book.palette,
                      category: book.category,
                      width: 192,
                    )
                  : PodcastArt(
                      paletteIndex: podcast!.palette,
                      size: 188,
                      icon: Icons.podcasts_rounded,
                    ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 21),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 13.5),
            ),
            const SizedBox(height: 12),
            Text(
              trackLine,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                color: _playing ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            _WaveBars(
              active: _playing,
              seed: _trackIndex + (book?.palette ?? podcast!.palette),
              color: scheme.primary,
              progress: progressFraction,
            ),
            const SizedBox(height: 6),
            Slider(
              value: _position.clamp(0.0, duration <= 0 ? 1.0 : duration),
              max: duration <= 0 ? 1.0 : duration,
              onChanged: _seek,
              onChangeEnd: (_) => _saveNow(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Text(
                    _fmt(_position),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _fmt(duration),
                    style: theme.textTheme.labelMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  tooltip: 'الفصل السابق',
                  onPressed: _trackIndex > 0 ? () => _changeTrack(_trackIndex - 1) : null,
                  iconSize: 32,
                  icon: const Icon(Icons.skip_previous_rounded),
                ),
                IconButton(
                  tooltip: 'إرجاع ١٠ ثوانٍ',
                  onPressed: () => _skip(-10),
                  iconSize: 28,
                  icon: const Icon(Icons.replay_10_rounded),
                ),
                IconButton.filled(
                  tooltip: _playing ? 'إيقاف مؤقت' : 'تشغيل',
                  onPressed: _togglePlay,
                  iconSize: 40,
                  padding: const EdgeInsets.all(16),
                  style: IconButton.styleFrom(
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                  ),
                  icon: Icon(
                    _playing
                        ? Icons.pause_rounded
                        : (_completed
                            ? Icons.replay_rounded
                            : Icons.play_arrow_rounded),
                  ),
                ),
                IconButton(
                  tooltip: 'تقديم ٣٠ ثانية',
                  onPressed: () => _skip(30),
                  iconSize: 28,
                  icon: const Icon(Icons.forward_30_rounded),
                ),
                IconButton(
                  tooltip: 'الفصل التالي',
                  onPressed: _trackIndex < _tracks.length - 1
                      ? () => _changeTrack(_trackIndex + 1)
                      : null,
                  iconSize: 32,
                  icon: const Icon(Icons.skip_next_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Center(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 46),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                ),
                onPressed: _cycleSpeed,
                icon: const Icon(Icons.speed_rounded, size: 20),
                label: Text('السرعة ${_speed == 1.0 ? '1' : _speed.toString()}×'),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(Icons.offline_pin_rounded, color: scheme.tertiary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      book != null
                          ? 'محفوظ للاستماع دون اتصال، ويُستأنف تلقائيًا من حيث توقفت.'
                          : 'الحلقة محفوظة للاستماع دون اتصال، وتُضاف إلى تقدمك عند انتهائها.',
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WaveBars extends StatefulWidget {
  const _WaveBars({
    required this.active,
    required this.seed,
    required this.color,
    required this.progress,
  });

  final bool active;
  final int seed;
  final Color color;
  final double progress;

  @override
  State<_WaveBars> createState() => _WaveBarsState();
}

class _WaveBarsState extends State<_WaveBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant _WaveBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.active && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _WavePainter(
              t: widget.active ? _controller.value : 0,
              seed: widget.seed,
              color: widget.color,
              progress: widget.progress,
            ),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  const _WavePainter({
    required this.t,
    required this.seed,
    required this.color,
    required this.progress,
  });

  final double t;
  final int seed;
  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const barCount = 42;
    final gap = size.width / barCount;
    final barWidth = math.max(2.0, gap * 0.46);
    final midY = size.height / 2;

    for (var i = 0; i < barCount; i++) {
      final phase = i * 0.62 + seed * 1.7;
      final wobble = 0.5 + 0.5 * math.sin(phase + t * (math.pi * 2));
      final shimmer = 0.5 + 0.5 * math.sin(phase * 0.53 - t * (math.pi * 2) * 1.3);
      final edge = 1 - ((i / (barCount - 1) - 0.5).abs() * 1.1);
      final amplitude = (0.22 + 0.78 * wobble * (0.55 + 0.45 * shimmer)) *
          edge.clamp(0.35, 1.0);
      final barHeight = math.max(5.0, size.height * amplitude);

      final played = (i + 0.5) / barCount <= progress;
      final paint = Paint()
        ..color = color.withValues(alpha: played ? 0.95 : 0.3)
        ..style = PaintingStyle.fill;

      final left = i * gap + (gap - barWidth) / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, midY - barHeight / 2, barWidth, barHeight),
        Radius.circular(barWidth),
      );
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.seed != seed;
}
