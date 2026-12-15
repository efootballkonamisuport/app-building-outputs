import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/note.dart';
import '../state/notes_store.dart';
import '../utils/date_label.dart';
import '../widgets/empty_state.dart';
import '../widgets/note_card.dart';
import 'editor_screen.dart';

enum _NoteFilter { all, pinned }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final NotesStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _search = TextEditingController();
  _NoteFilter _filter = _NoteFilter.all;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Note> _visibleNotes(List<Note> all) {
    final String query = _query.trim().toLowerCase();
    return all.where((Note note) {
      if (_filter == _NoteFilter.pinned && !note.pinned) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return note.title.toLowerCase().contains(query) ||
          note.body.toLowerCase().contains(query);
    }).toList();
  }

  void _clearSearch() {
    _search.clear();
    setState(() => _query = '');
  }

  Future<void> _openEditor({Note? note}) async {
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final Note? saved = await Navigator.of(context).push<Note>(
      PageRouteBuilder<Note>(
        transitionDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 300),
        reverseTransitionDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 240),
        pageBuilder: (BuildContext context, Animation<double> animation,
            Animation<double> secondaryAnimation) {
          return EditorScreen(store: widget.store, note: note);
        },
        transitionsBuilder: (BuildContext context, Animation<double> animation,
            Animation<double> secondaryAnimation, Widget child) {
          final Animation<double> curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.035),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );

    if (!mounted || saved == null) {
      return;
    }
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Saved "${saved.title}"',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _deleteNote(Note note) {
    widget.store.deleteNote(note.id);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Deleted "${note.title}"',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => widget.store.restoreNote(note),
        ),
      ),
    );
  }

  Future<void> _showActions(Note note) async {
    final String? action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
                _SheetAction(
                  icon: note.pinned
                      ? Icons.push_pin_outlined
                      : Icons.push_pin_rounded,
                  label: note.pinned ? 'Unpin note' : 'Pin to top',
                  onTap: () => Navigator.of(context).pop('pin'),
                ),
                _SheetAction(
                  icon: Icons.edit_rounded,
                  label: 'Edit note',
                  onTap: () => Navigator.of(context).pop('edit'),
                ),
                _SheetAction(
                  icon: Icons.delete_outline_rounded,
                  label: 'Delete note',
                  destructive: true,
                  onTap: () => Navigator.of(context).pop('delete'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) {
      return;
    }
    switch (action) {
      case 'pin':
        HapticFeedback.selectionClick();
        widget.store.togglePin(note.id);
      case 'edit':
        final Note? current = widget.store.findById(note.id) ?? note;
        await _openEditor(note: current);
      case 'delete':
        HapticFeedback.mediumImpact();
        _deleteNote(note);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: widget.store,
          builder: (BuildContext context, Widget? child) {
            final List<Note> all = widget.store.notes;
            final List<Note> visible = _visibleNotes(all);
            final int pinned = widget.store.pinnedCount;

            return CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(
                                Icons.edit_note_rounded,
                                size: 20,
                                color: scheme.onPrimary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'ICON PROBE',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.primary,
                                  letterSpacing: 2.4,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _CountPill(count: all.length),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text(
                          greetingFor(DateTime.now()),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Keep a thought.',
                          style: theme.textTheme.displaySmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _subtitle(all.length, pinned),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _search,
                          textInputAction: TextInputAction.search,
                          onChanged: (String value) =>
                              setState(() => _query = value),
                          decoration: InputDecoration(
                            hintText: 'Search your notes',
                            prefixIcon:
                                const Icon(Icons.search_rounded, size: 21),
                            suffixIcon: _query.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Clear search',
                                    onPressed: _clearSearch,
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            _FilterPill(
                              label: 'All notes',
                              selected: _filter == _NoteFilter.all,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _filter = _NoteFilter.all);
                              },
                            ),
                            _FilterPill(
                              label: 'Pinned',
                              selected: _filter == _NoteFilter.pinned,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _filter = _NoteFilter.pinned);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
                if (visible.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _emptyState(all, pinned),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    sliver: SliverList.separated(
                      itemCount: visible.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (BuildContext context, int index) {
                        final Note note = visible[index];
                        return Dismissible(
                          key: ValueKey<String>(note.id),
                          direction: DismissDirection.endToStart,
                          onDismissed: (_) => _deleteNote(note),
                          background: _DismissBackground(
                            color: scheme.error,
                            onColor: scheme.onError,
                          ),
                          child: NoteCard(
                            note: note,
                            onTap: () => _openEditor(note: note),
                            onLongPress: () => _showActions(note),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: FilledButton.icon(
            onPressed: () {
              HapticFeedback.lightImpact();
              _openEditor();
            },
            icon: const Icon(Icons.add_rounded, size: 22),
            label: const Text('New note'),
          ),
        ),
      ),
    );
  }

  String _subtitle(int count, int pinned) {
    if (count == 0) {
      return 'A fresh page, waiting for the first line.';
    }
    if (pinned > 0) {
      return count == 1
          ? '1 note kept close, $pinned pinned.'
          : '$count notes kept close, $pinned pinned.';
    }
    return count == 1 ? '1 note kept close.' : '$count notes kept close.';
  }

  Widget _emptyState(List<Note> all, int pinned) {
    if (_query.trim().isNotEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: 'No notes match',
        message: 'Try a different word, or clear the search to see everything.',
        actionLabel: 'Clear search',
        onAction: _clearSearch,
      );
    }
    if (_filter == _NoteFilter.pinned) {
      return EmptyState(
        icon: Icons.push_pin_outlined,
        title: 'Nothing pinned yet',
        message: pinned == 0
            ? 'Open any note and tap the pin to keep it at the top.'
            : 'Pinned notes will appear here.',
        actionLabel: 'Show all notes',
        onAction: () => setState(() => _filter = _NoteFilter.all),
      );
    }
    return EmptyState(
      icon: Icons.edit_note_rounded,
      title: 'A blank page, ready',
      message: 'Tap New note and keep the first thing on your mind.',
      actionLabel: 'Write a note',
      onAction: () {
        HapticFeedback.lightImpact();
        _openEditor();
      },
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Text(
        count == 1 ? '1 note' : '$count notes',
        style: theme.textTheme.labelSmall?.copyWith(
          color: scheme.onSurfaceVariant,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: selected ? scheme.primary : scheme.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (selected) ...<Widget>[
                Icon(Icons.check_rounded, size: 17, color: scheme.onPrimary),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: selected ? scheme.onPrimary : scheme.onSurface,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetAction extends StatelessWidget {
  const _SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color color = destructive ? scheme.error : scheme.onSurface;
    return ListTile(
      onTap: onTap,
      minVerticalPadding: 14,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: Icon(icon, color: color),
      title: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .bodyLarge
            ?.copyWith(color: color, fontWeight: FontWeight.w500),
      ),
    );
  }
}

class _DismissBackground extends StatelessWidget {
  const _DismissBackground({required this.color, required this.onColor});

  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.delete_outline_rounded, color: onColor),
          const SizedBox(width: 8),
          Text(
            'Delete',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: onColor,
                ),
          ),
        ],
      ),
    );
  }
}
