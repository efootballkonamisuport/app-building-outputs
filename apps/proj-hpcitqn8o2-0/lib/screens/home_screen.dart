import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../models/day_counter.dart';
import '../state/app_settings.dart';
import '../state/counter_store.dart';
import '../widgets/counter_card.dart';
import '../widgets/counter_editor_sheet.dart';
import '../widgets/delete_counter_dialog.dart';
import '../widgets/language_sheet.dart';
import 'counter_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.settings,
  });

  final CounterStore store;
  final AppSettings settings;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _filterIndex = 0;

  Future<void> _openLanguageSheet() {
    return showLanguageSheet(context, widget.settings);
  }

  CounterKind get _newCounterKind {
    return switch (_filterIndex) {
      1 => CounterKind.person,
      2 => CounterKind.event,
      _ => CounterKind.person,
    };
  }

  Future<void> _addCounter() async {
    final l10n = L10n.of(context);
    final result = await showCounterEditorSheet(
      context: context,
      id: widget.store.createId(),
      initialKind: _newCounterKind,
    );
    if (result == null || !mounted) return;
    widget.store.add(result);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(l10n.counterAdded)));
  }

  Future<void> _editCounter(DayCounter counter) async {
    final l10n = L10n.of(context);
    final result = await showCounterEditorSheet(
      context: context,
      id: counter.id,
      initialKind: counter.kind,
      existing: counter,
    );
    if (result == null || !mounted) return;
    widget.store.update(result);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(l10n.counterUpdated)));
  }

  void _resetCounter(DayCounter counter) {
    final l10n = L10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final oldAnchor = widget.store.resetToZero(counter.id);
    if (oldAnchor == null) return;
    HapticFeedback.mediumImpact();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.resetDone),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => widget.store.restoreAnchor(counter.id, oldAnchor),
        ),
      ),
    );
  }

  Future<void> _deleteCounter(DayCounter counter) async {
    final l10n = L10n.of(context);
    final confirmed = await showDeleteCounterDialog(context, counter);
    if (!confirmed || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final removed = widget.store.remove(counter.id);
    if (removed == null) return;
    HapticFeedback.mediumImpact();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.deleted),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () =>
              widget.store.insertAt(removed.index, removed.item),
        ),
      ),
    );
  }

  void _openDetail(DayCounter counter) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) {
          return CounterDetailScreen(
            store: widget.store,
            counterId: counter.id,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final l10n = L10n.of(context);
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final counts = widget.store.counters;
        final peopleCount = counts
            .where((counter) => counter.kind == CounterKind.person)
            .length;
        final eventsCount = counts.length - peopleCount;
        final List<DayCounter> visible = switch (_filterIndex) {
          1 => counts
              .where((counter) => counter.kind == CounterKind.person)
              .toList(growable: false),
          2 => counts
              .where((counter) => counter.kind == CounterKind.event)
              .toList(growable: false),
          _ => counts.toList(growable: false),
        };
        final now = DateTime.now();
        final dateLabel = MaterialLocalizations.of(
          context,
        ).formatFullDate(now);
        final isEmpty = visible.isEmpty;

        final String emptyTitle = switch (_filterIndex) {
          1 => l10n.emptyPeopleTitle,
          2 => l10n.emptyEventsTitle,
          _ => l10n.emptyAllTitle,
        };
        final String emptyBody = switch (_filterIndex) {
          1 => l10n.emptyPeopleBody,
          2 => l10n.emptyEventsBody,
          _ => l10n.emptyAllBody,
        };
        final IconData emptyIcon = switch (_filterIndex) {
          1 => Icons.people_outline_rounded,
          2 => Icons.event_outlined,
          _ => Icons.hourglass_empty_rounded,
        };

        return Scaffold(
          body: CustomScrollView(
            key: const PageStorageKey<String>('home-scroll'),
            slivers: <Widget>[
              SliverAppBar.large(
                title: Text(l10n.appTitle),
                actions: <Widget>[
                  IconButton(
                    tooltip: l10n.language,
                    onPressed: _openLanguageSheet,
                    icon: const Icon(Icons.translate_rounded),
                  ),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList.list(
                  children: <Widget>[
                    _SummaryCard(
                      dateLabel: dateLabel,
                      counters: counts.length,
                      people: peopleCount,
                      events: eventsCount,
                    ),
                    const SizedBox(height: 16),
                    if (!isEmpty) ...<Widget>[
                      FilledButton.icon(
                        onPressed: _addCounter,
                        icon: const Icon(Icons.add_rounded),
                        label: Text(l10n.newCounter),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              l10n.yourCounters,
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          _CountBadge(count: visible.length, l10n: l10n),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (final counter in visible) ...<Widget>[
                        CounterCard(
                          key: ValueKey<String>(counter.id),
                          counter: counter,
                          now: now,
                          onOpen: () => _openDetail(counter),
                          onEdit: () => _editCounter(counter),
                          onDelete: () => _deleteCounter(counter),
                          onReset: () => _resetCounter(counter),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ] else ...<Widget>[
                      const SizedBox(height: 8),
                      _EmptyState(
                        icon: emptyIcon,
                        title: emptyTitle,
                        body: emptyBody,
                        actionLabel: _filterIndex == 0
                            ? l10n.addFirstCounter
                            : l10n.addCounter,
                        onAction: _addCounter,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _filterIndex,
            onDestinationSelected: (index) {
              if (index == _filterIndex) return;
              HapticFeedback.selectionClick();
              setState(() => _filterIndex = index);
            },
            destinations: <NavigationDestination>[
              NavigationDestination(
                icon: const Icon(Icons.dashboard_outlined),
                selectedIcon: const Icon(Icons.dashboard_rounded),
                label: l10n.navAll,
              ),
              NavigationDestination(
                icon: const Icon(Icons.people_outline_rounded),
                selectedIcon: const Icon(Icons.people_rounded),
                label: l10n.navPeople,
              ),
              NavigationDestination(
                icon: const Icon(Icons.event_outlined),
                selectedIcon: const Icon(Icons.event_rounded),
                label: l10n.navEvents,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.dateLabel,
    required this.counters,
    required this.people,
    required this.events,
  });

  final String dateLabel;
  final int counters;
  final int people;
  final int events;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final foreground = scheme.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.today_rounded, size: 18, color: foreground),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  dateLabel,
                  style: textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.hourglass_top_rounded,
                  color: scheme.onPrimary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.summaryTitle,
                      style: textTheme.titleLarge?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.countersSummary(counters, people, events),
                      style: textTheme.bodyMedium?.copyWith(
                        color: foreground.withValues(alpha: 0.86),
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count, required this.l10n});

  final int count;
  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        l10n.formatNumber(count),
        style: textTheme.labelLarge?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 34,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.add_rounded),
              label: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}
