import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenJournal,
    required this.onOpenSerenity,
  });

  final VoidCallback onOpenJournal;
  final VoidCallback onOpenSerenity;

  void _selectMood(ReflectionState state, Mood mood) {
    HapticFeedback.selectionClick();
    state.setCheckIn(mood);
  }

  void _showAnotherPrompt(ReflectionState state) {
    HapticFeedback.selectionClick();
    state.showAnotherPrompt();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = context.scheme;
    final texts = context.texts;
    final now = DateTime.now();
    final entries = state.entries;
    final checkInMood = state.checkInMood;

    return CustomScrollView(
      key: const PageStorageKey<String>('home-scroll'),
      slivers: [
        SliverAppBar.large(
          automaticallyImplyLeading: false,
          title: const Text('تأمل'),
          actions: [
            IconButton(
              tooltip: 'عن تأمل',
              onPressed: () => showAboutAppSheet(context),
              icon: const Icon(Icons.info_outline_rounded),
            ),
            const SizedBox(width: 4),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                formatLongDate(now),
                style: texts.labelLarge?.copyWith(color: scheme.primary),
              ),
              const SizedBox(height: 6),
              Text(
                greetingFor(now),
                style: texts.headlineSmall?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'هنا مساحة لقلبك: اكتب ما يثقل صدرك، وخذ خطوة أهدأ نحو الناس.',
                style: texts.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              _PromptCard(
                prompt: state.todayPrompt,
                onWrite: () =>
                    composeEntry(context, state, prompt: state.todayPrompt),
                onAnother: () => _showAnotherPrompt(state),
              ),
              const SizedBox(height: 28),
              const SectionHeading(title: 'كيف حال قلبك؟'),
              const SizedBox(height: 4),
              Text(
                'اختر الأقرب لما تشعر به الآن.',
                style: texts.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final mood in Mood.values)
                    MoodOptionChip(
                      mood: mood,
                      selected: checkInMood == mood,
                      onSelected: () => _selectMood(state, mood),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: checkInMood == null
                      ? const _MoodHint(key: ValueKey<String>('mood-hint'))
                      : _MoodReflection(
                          key: ValueKey<Mood>(checkInMood),
                          mood: checkInMood,
                        ),
                ),
              ),
              const SizedBox(height: 24),
              _CalmCta(onTap: onOpenSerenity),
              const SizedBox(height: 28),
              SectionHeading(
                title: 'أحدث الخواطر',
                actionLabel: 'عرض الكل',
                onAction: onOpenJournal,
              ),
              const SizedBox(height: 8),
              if (entries.isEmpty)
                _LatestEmpty(onOpenJournal: onOpenJournal)
              else
                for (final entry in entries.take(2))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: EntryCard(entry: entry, maxLines: 3),
                  ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _PromptCard extends StatelessWidget {
  const _PromptCard({
    required this.prompt,
    required this.onWrite,
    required this.onAnother,
  });

  final String prompt;
  final VoidCallback onWrite;
  final VoidCallback onAnother;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final texts = context.texts;
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: ColoredBox(
        color: scheme.primaryContainer,
        child: Stack(
          children: [
            Positioned(
              left: -28,
              bottom: -36,
              child: ExcludeSemantics(
                child: Icon(
                  Icons.spa_rounded,
                  size: 168,
                  color: scheme.onPrimaryContainer.withValues(alpha: 0.08),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.onPrimaryContainer.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 16,
                          color: scheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'تأمل اليوم',
                            style: texts.labelMedium?.copyWith(
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    prompt,
                    style: texts.headlineSmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: onWrite,
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text('اكتب ما في قلبك'),
                      ),
                      TextButton.icon(
                        onPressed: onAnother,
                        style: TextButton.styleFrom(
                          foregroundColor: scheme.onPrimaryContainer,
                        ),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('تأمل آخر'),
                      ),
                    ],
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

class _MoodHint extends StatelessWidget {
  const _MoodHint({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final texts = context.texts;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.favorite_border_rounded,
            size: 22,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'ستظهر هنا كلمة قريبة منك بعد الاختيار.',
              style: texts.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodReflection extends StatelessWidget {
  const _MoodReflection({super.key, required this.mood});

  final Mood mood;

  @override
  Widget build(BuildContext context) {
    final tone = context.moodColors(mood);
    final texts = context.texts;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tone.container,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(mood.icon, size: 24, color: tone.onContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              mood.supportLine,
              style: texts.bodyLarge?.copyWith(
                color: tone.onContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalmCta extends StatelessWidget {
  const _CalmCta({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final texts = context.texts;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.air_rounded,
              color: scheme.onSecondaryContainer,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'دقيقة لتهدئة صدرك',
                  style: texts.titleMedium?.copyWith(color: scheme.onSurface),
                ),
                const SizedBox(height: 4),
                Text(
                  'ثلاث أنفاس هادئة تعيدك إلى نفسك قبل أن ترد أو تخطو.',
                  style: texts.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: onTap,
                  icon: const Icon(Icons.air_rounded),
                  label: const Text('خذ نفساً'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LatestEmpty extends StatelessWidget {
  const _LatestEmpty({required this.onOpenJournal});

  final VoidCallback onOpenJournal;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final texts = context.texts;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'لم تكتب خاطرة بعد.',
            style: texts.titleMedium?.copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: 4),
          Text(
            'جملة واحدة صادقة تكفي لتفتح الباب.',
            style: texts.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: onOpenJournal,
            icon: const Icon(Icons.menu_book_rounded),
            label: const Text('افتح يومياتي'),
          ),
        ],
      ),
    );
  }
}
