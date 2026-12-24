import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../widgets/cards.dart';
import '../widgets/covers.dart';
import 'audio_player_screen.dart';

class PodcastDetailScreen extends StatelessWidget {
  const PodcastDetailScreen({super.key, required this.podcast});

  final Podcast podcast;

  void _play(BuildContext context, PodcastEpisode episode) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AudioPlayerScreen(
          podcast: podcast,
          episode: episode,
        ),
      ),
    );
  }

  String _fmt(double seconds) {
    final total = seconds.floor().clamp(0, 359999);
    final m = total ~/ 60;
    final s = total % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = LibraryScope.of(context);

    final completedCount = state.completedEpisodesCount(podcast.id);
    final allDone = completedCount >= podcast.episodes.length;
    PodcastEpisode nextEpisode = podcast.episodes.first;
    for (final e in podcast.episodes) {
      if (!state.isEpisodeCompleted(e.id)) {
        nextEpisode = e;
        break;
      }
    }
    final totalMinutes =
        podcast.episodes.fold<int>(0, (sum, e) => sum + e.minutes);

    return Scaffold(
      appBar: AppBar(
        title: const Text('بودكاست'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PodcastArt(paletteIndex: podcast.palette, size: 104),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(podcast.title, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      '${podcast.host} • ${podcast.tagline}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: [
                        MetaText(
                          icon: Icons.graphic_eq_rounded,
                          label: '${podcast.episodes.length} حلقات',
                        ),
                        MetaText(
                          icon: Icons.schedule_rounded,
                          label: '$totalMinutes دقيقة',
                        ),
                        if (completedCount > 0)
                          MetaText(
                            icon: Icons.task_alt_rounded,
                            label: 'استمعت $completedCount',
                            color: scheme.tertiary,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            podcast.description,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              fontSize: 15.5,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _play(context, nextEpisode),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(
                allDone ? 'أعد الاستماع من البداية' : 'استمع إلى الحلقة التالية',
              ),
            ),
          ),
          const SizedBox(height: 26),
          SectionHeader(
            title: 'الحلقات',
            subtitle: 'اختر حلقة وابدأ الاستماع',
          ),
          for (final episode in podcast.episodes)
            _EpisodeTile(
              episode: episode,
              podcast: podcast,
              done: state.isEpisodeCompleted(episode.id),
              resumeLabel: _resumeLabel(state, episode),
              onTap: () => _play(context, episode),
            ),
        ],
      ),
    );
  }

  String? _resumeLabel(LibraryState state, PodcastEpisode episode) {
    if (state.isEpisodeCompleted(episode.id)) return null;
    final ap = state.episodeProgressFor(episode.id);
    if (ap == null || ap.positionSeconds < 5) return null;
    return 'توقفت عند ${_fmt(ap.positionSeconds)}';
  }
}

class _EpisodeTile extends StatelessWidget {
  const _EpisodeTile({
    required this.episode,
    required this.podcast,
    required this.done,
    required this.resumeLabel,
    required this.onTap,
  });

  final PodcastEpisode episode;
  final Podcast podcast;
  final bool done;
  final String? resumeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? scheme.tertiaryContainer
                        : scheme.primaryContainer,
                  ),
                  child: Icon(
                    done ? Icons.check_rounded : Icons.play_arrow_rounded,
                    size: 24,
                    color: done
                        ? scheme.onTertiaryContainer
                        : scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        episode.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        episode.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.55),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        children: [
                          MetaText(
                            icon: Icons.schedule_rounded,
                            label: '${episode.minutes} دقيقة',
                          ),
                          if (done)
                            MetaText(
                              icon: Icons.task_alt_rounded,
                              label: 'اكتملت',
                              color: scheme.tertiary,
                            )
                          else if (resumeLabel != null)
                            MetaText(
                              icon: Icons.play_circle_outline_rounded,
                              label: resumeLabel!,
                              color: scheme.primary,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Icon(
                    Icons.chevron_left_rounded,
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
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
