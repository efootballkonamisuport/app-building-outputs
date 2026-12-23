import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/day_counter.dart';
import '../theme.dart';
import 'day_count_text.dart';
import 'emoji_tile.dart';

enum _CardAction { edit, delete }

class CounterCard extends StatelessWidget {
  const CounterCard({
    super.key,
    required this.counter,
    required this.now,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
    required this.onReset,
  });

  final DayCounter counter;
  final DateTime now;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final days = counter.daysOn(now);
    final since = counter.mode == CountingMode.since;
    final targetPassed = counter.targetPassedOn(now);
    final dateLabel = MaterialLocalizations.of(
      context,
    ).formatMediumDate(counter.anchorDate);
    final typeLabel = counter.kind == CounterKind.person
        ? l10n.person
        : l10n.event;
    final kindIcon = counter.kind == CounterKind.person
        ? Icons.person_outline_rounded
        : Icons.event_outlined;
    final nextMilestone = ((days ~/ 100) + 1) * 100;
    final progress = (days % 100) / 100;
    final solid = CounterAccent.solid(scheme, counter.accent);
    final container = CounterAccent.container(scheme, counter.accent);
    final hasNote = counter.note.trim().isNotEmpty;
    final resetTooltip = days == 0 ? l10n.alreadyAtZero : l10n.resetToZero;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Hero(
                    tag: 'counter-emoji-${counter.id}',
                    child: EmojiTile(
                      emoji: counter.emoji,
                      accent: counter.accent,
                      size: 56,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          counter.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: <Widget>[
                            Icon(
                              kindIcon,
                              size: 16,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                '$typeLabel  ·  $dateLabel',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  PopupMenuButton<_CardAction>(
                    tooltip: l10n.moreActions,
                    icon: Icon(
                      Icons.more_horiz_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                    onSelected: (action) {
                      switch (action) {
                        case _CardAction.edit:
                          onEdit();
                          break;
                        case _CardAction.delete:
                          onDelete();
                          break;
                      }
                    },
                    itemBuilder: (menuContext) {
                      return <PopupMenuEntry<_CardAction>>[
                        PopupMenuItem<_CardAction>(
                          value: _CardAction.edit,
                          child: _MenuRow(
                            icon: Icons.edit_outlined,
                            label: l10n.edit,
                            color: scheme.onSurface,
                          ),
                        ),
                        PopupMenuItem<_CardAction>(
                          value: _CardAction.delete,
                          child: _MenuRow(
                            icon: Icons.delete_outline_rounded,
                            label: l10n.delete,
                            color: scheme.error,
                          ),
                        ),
                      ];
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: DayCountText(
                      count: days,
                      unit: l10n.daysUnit(days),
                      l10n: l10n,
                      compact: true,
                      numberColor: solid,
                    ),
                  ),
                  const SizedBox(width: 10),
                  _DirectionPill(
                    mode: counter.mode,
                    accent: counter.accent,
                  ),
                ],
              ),
              if (since) ...<Widget>[
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: container,
                    color: solid,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.nextMilestone(nextMilestone),
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ] else if (targetPassed) ...<Widget>[
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.event_busy_rounded,
                      size: 16,
                      color: scheme.error,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.targetReached,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (hasNote) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  counter.note.trim(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
              const SizedBox(height: 4),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Tooltip(
                  message: resetTooltip,
                  child: TextButton.icon(
                    onPressed: days == 0 ? null : onReset,
                    style: TextButton.styleFrom(
                      foregroundColor: scheme.primary,
                    ),
                    icon: const Icon(Icons.restart_alt_rounded, size: 18),
                    label: Text(l10n.resetToZero),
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

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: color)),
      ],
    );
  }
}

class _DirectionPill extends StatelessWidget {
  const _DirectionPill({required this.mode, required this.accent});

  final CountingMode mode;
  final int accent;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final foreground = CounterAccent.onContainer(scheme, accent);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: CounterAccent.container(scheme, accent),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            mode == CountingMode.since
                ? Icons.history_rounded
                : Icons.hourglass_bottom_rounded,
            size: 16,
            color: foreground,
          ),
          const SizedBox(width: 4),
          Text(
            mode == CountingMode.since ? l10n.since : l10n.until,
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
