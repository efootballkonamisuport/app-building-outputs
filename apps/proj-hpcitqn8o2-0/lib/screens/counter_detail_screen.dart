import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../models/day_counter.dart';
import '../state/counter_store.dart';
import '../theme.dart';
import '../widgets/counter_editor_sheet.dart';
import '../widgets/day_count_text.dart';
import '../widgets/delete_counter_dialog.dart';
import '../widgets/emoji_tile.dart';

class CounterDetailScreen extends StatelessWidget {
  const CounterDetailScreen({
    super.key,
    required this.store,
    required this.counterId,
  });

  final CounterStore store;
  final String counterId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l10n = L10n.of(context);
        final counter = store.findById(counterId);
        if (counter == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.detailsTitle)),
            body: Center(child: Text(l10n.emptyHint)),
          );
        }

        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final now = DateTime.now();
        final days = counter.daysOn(now);
        final since = counter.mode == CountingMode.since;
        final targetPassed = counter.targetPassedOn(now);
        final dateText = MaterialLocalizations.of(
          context,
        ).formatMediumDate(counter.anchorDate);
        final accentContainer = CounterAccent.container(
          scheme,
          counter.accent,
        );
        final accentOn = CounterAccent.onContainer(scheme, counter.accent);
        final nextMilestone = ((days ~/ 100) + 1) * 100;
        final progress = (days % 100) / 100;
        final kindIcon = counter.kind == CounterKind.person
            ? Icons.person_rounded
            : Icons.event_rounded;
        final kindLabel = counter.kind == CounterKind.person
            ? l10n.person
            : l10n.event;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.detailsTitle),
            actions: <Widget>[
              IconButton(
                tooltip: l10n.edit,
                onPressed: () => _editCounter(context, counter),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          body: Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  children: <Widget>[
                    Center(
                      child: Hero(
                        tag: 'counter-emoji-${counter.id}',
                        child: EmojiTile(
                          emoji: counter.emoji,
                          accent: counter.accent,
                          size: 104,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      counter.title,
                      textAlign: TextAlign.center,
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        _InfoPill(
                          icon: kindIcon,
                          label: kindLabel,
                          background: scheme.surfaceContainerHighest,
                          foreground: scheme.onSurfaceVariant,
                        ),
                        _InfoPill(
                          icon: since
                              ? Icons.history_rounded
                              : Icons.hourglass_bottom_rounded,
                          label: since ? l10n.since : l10n.until,
                          background: accentContainer,
                          foreground: accentOn,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
                      decoration: BoxDecoration(
                        color: accentContainer,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Column(
                        children: <Widget>[
                          if (targetPassed) ...<Widget>[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Icon(
                                  Icons.event_busy_rounded,
                                  size: 18,
                                  color: accentOn,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    l10n.targetReached,
                                    style: textTheme.labelLarge?.copyWith(
                                      color: accentOn,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                          ],
                          SizedBox(
                            width: double.infinity,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 260),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (child, animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: ScaleTransition(
                                    scale: Tween<double>(
                                      begin: 0.94,
                                      end: 1,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                );
                              },
                              child: DayCountText(
                                key: ValueKey<String>(
                                  '${counter.id}-$days-${counter.mode.name}',
                                ),
                                count: days,
                                unit: l10n.daysUnit(days),
                                l10n: l10n,
                                numberColor: accentOn,
                                unitColor: accentOn.withValues(alpha: 0.82),
                                alignment: Alignment.center,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.countCaption(days, since: since),
                            textAlign: TextAlign.center,
                            style: textTheme.titleMedium?.copyWith(
                              color: accentOn.withValues(alpha: 0.88),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 22),
                          if (since) ...<Widget>[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 8,
                                backgroundColor: accentOn.withValues(
                                  alpha: 0.16,
                                ),
                                color: accentOn,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              l10n.nextMilestone(nextMilestone),
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium?.copyWith(
                                color: accentOn.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ] else ...<Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: accentOn.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    Icons.event_available_rounded,
                                    size: 18,
                                    color: accentOn,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      dateText,
                                      style: textTheme.labelLarge?.copyWith(
                                        color: accentOn,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _DetailTile(
                      icon: since
                          ? Icons.flag_outlined
                          : Icons.event_outlined,
                      label: since ? l10n.startDate : l10n.targetDate,
                      value: dateText,
                      accent: counter.accent,
                    ),
                    if (counter.note.trim().isNotEmpty) ...<Widget>[
                      const SizedBox(height: 12),
                      _DetailTile(
                        icon: Icons.notes_rounded,
                        label: l10n.noteSectionLabel,
                        value: counter.note.trim(),
                        accent: counter.accent,
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: scheme.surface,
                  border: Border(
                    top: BorderSide(
                      color: scheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      FilledButton.icon(
                        onPressed: () => _editCounter(context, counter),
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(l10n.editCounter),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: <Widget>[
                          Tooltip(
                            message: days == 0
                                ? l10n.alreadyAtZero
                                : l10n.resetToZero,
                            child: OutlinedButton.icon(
                              onPressed: days == 0
                                  ? null
                                  : () => _resetCounter(context, counter),
                              icon: const Icon(Icons.restart_alt_rounded),
                              label: Text(l10n.resetToZero),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _deleteCounter(context, counter),
                            style: TextButton.styleFrom(
                              foregroundColor: scheme.error,
                            ),
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: Text(l10n.delete),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _editCounter(BuildContext context, DayCounter counter) async {
    final l10n = L10n.of(context);
    final result = await showCounterEditorSheet(
      context: context,
      id: counter.id,
      initialKind: counter.kind,
      existing: counter,
    );
    if (result == null) return;
    store.update(result);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(l10n.counterUpdated)));
  }

  void _resetCounter(BuildContext context, DayCounter counter) {
    final l10n = L10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final oldAnchor = store.resetToZero(counter.id);
    if (oldAnchor == null) return;
    HapticFeedback.mediumImpact();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.resetDone),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => store.restoreAnchor(counter.id, oldAnchor),
        ),
      ),
    );
  }

  Future<void> _deleteCounter(BuildContext context, DayCounter counter) async {
    final l10n = L10n.of(context);
    final confirmed = await showDeleteCounterDialog(context, counter);
    if (!confirmed || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    navigator.pop();
    final removed = store.remove(counter.id);
    if (removed == null) return;
    HapticFeedback.mediumImpact();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.deleted),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => store.insertAt(removed.index, removed.item),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final int accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: CounterAccent.container(scheme, accent),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: CounterAccent.onContainer(scheme, accent),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
