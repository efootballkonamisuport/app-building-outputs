import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/note.dart';
import '../state/notes_store.dart';
import '../theme/app_theme.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, required this.store, this.note});

  final NotesStore store;
  final Note? note;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late final TextEditingController _title;
  late final TextEditingController _body;
  late final String _initialTitle;
  late final String _initialBody;
  late final NoteTint _initialTint;
  late final bool _initialPinned;

  late NoteTint _tint;
  late bool _pinned;
  bool _ignoreDirty = false;

  @override
  void initState() {
    super.initState();
    final Note? note = widget.note;
    _initialTitle = note?.title ?? '';
    _initialBody = note?.body ?? '';
    _initialTint = note?.tint ?? NoteTint.paper;
    _initialPinned = note?.pinned ?? false;
    _title = TextEditingController(text: _initialTitle)
      ..addListener(_onChanged);
    _body = TextEditingController(text: _initialBody)..addListener(_onChanged);
    _tint = _initialTint;
    _pinned = _initialPinned;
  }

  @override
  void dispose() {
    _title
      ..removeListener(_onChanged)
      ..dispose();
    _body
      ..removeListener(_onChanged)
      ..dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  bool get _dirty =>
      _title.text != _initialTitle ||
      _body.text != _initialBody ||
      _tint != _initialTint ||
      _pinned != _initialPinned;

  bool get _reducedMotion =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  int get _wordCount {
    final String all = '${_title.text} ${_body.text}'.trim();
    if (all.isEmpty) {
      return 0;
    }
    return all.split(RegExp(r'\s+')).where((String w) => w.isNotEmpty).length;
  }

  String _wordLabel() {
    if (_wordCount == 0) {
      return 'No words yet';
    }
    return _wordCount == 1 ? '1 word' : '$_wordCount words';
  }

  String _firstLine(String text) {
    final String line = text.split('\n').first.trim();
    if (line.length <= 64) {
      return line;
    }
    return '${line.substring(0, 61).trimRight()}...';
  }

  Future<bool> _confirmDiscard() async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Discard this note?'),
          content: const Text('Your changes will not be saved.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep editing'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Discard'),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  Future<void> _requestClose() async {
    if (_ignoreDirty || !_dirty) {
      Navigator.of(context).pop();
      return;
    }
    final bool discard = await _confirmDiscard();
    if (discard && mounted) {
      setState(() => _ignoreDirty = true);
      Navigator.of(context).pop();
    }
  }

  void _togglePin() {
    HapticFeedback.selectionClick();
    setState(() => _pinned = !_pinned);
  }

  void _save() {
    final String title = _title.text.trim();
    final String body = _body.text.trim();
    if (title.isEmpty && body.isEmpty) {
      final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Add a title or a line before saving.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final String finalTitle = title.isEmpty ? _firstLine(body) : title;
    final Note saved;
    if (widget.note == null) {
      saved = widget.store.addNote(
        title: finalTitle,
        body: body,
        tint: _tint,
        pinned: _pinned,
      );
    } else {
      saved = widget.note!.copyWith(
        title: finalTitle,
        body: body,
        tint: _tint,
        pinned: _pinned,
        updatedAt: DateTime.now(),
      );
      widget.store.updateNote(saved);
    }

    HapticFeedback.mediumImpact();
    setState(() => _ignoreDirty = true);
    Navigator.of(context).pop(saved);
  }

  Future<void> _delete() async {
    final Note note = widget.note!;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        final ColorScheme scheme = Theme.of(context).colorScheme;
        return AlertDialog(
          title: const Text('Delete this note?'),
          content: Text('"${note.title}" will be removed.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep note'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    widget.store.deleteNote(note.id);
    HapticFeedback.mediumImpact();
    setState(() => _ignoreDirty = true);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Note deleted'),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => widget.store.restoreNote(note),
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isNew = widget.note == null;

    return PopScope(
      canPop: _ignoreDirty || !_dirty,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) {
          return;
        }
        _requestClose();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Close editor',
            onPressed: _requestClose,
            icon: const Icon(Icons.close_rounded),
          ),
          title: Text(
            isNew ? 'New note' : 'Edit note',
            style: theme.textTheme.titleMedium,
          ),
          actions: <Widget>[
            IconButton(
              tooltip: _pinned ? 'Unpin note' : 'Pin note',
              onPressed: _togglePin,
              icon: AnimatedSwitcher(
                duration: _reducedMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  final Animation<double> curved = CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutBack,
                  );
                  return ScaleTransition(
                    scale: curved,
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: Icon(
                  _pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                  key: ValueKey<bool>(_pinned),
                  color: _pinned ? scheme.secondary : scheme.onSurfaceVariant,
                ),
              ),
            ),
            if (!isNew)
              IconButton(
                tooltip: 'Delete note',
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            const SizedBox(width: 4),
          ],
        ),
        body: SafeArea(
          top: false,
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 12, 0),
                child: Row(
                  children: <Widget>[
                    Text(
                      '${NoteTintColors.label(_tint)} tone',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const Spacer(),
                    for (final NoteTint tint in NoteTint.values)
                      _TintDot(
                        tint: tint,
                        selected: tint == _tint,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _tint = tint);
                        },
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      TextField(
                        controller: _title,
                        autofocus: isNew,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        style: theme.textTheme.headlineSmall,
                        decoration: InputDecoration(
                          hintText: 'Title',
                          filled: false,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 12),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          hintStyle: theme.textTheme.headlineSmall?.copyWith(
                            color:
                                scheme.onSurfaceVariant.withValues(alpha: 0.55),
                          ),
                        ),
                      ),
                      Divider(color: scheme.outlineVariant),
                      Expanded(
                        child: TextField(
                          controller: _body,
                          expands: true,
                          maxLines: null,
                          minLines: null,
                          textAlignVertical: TextAlignVertical.top,
                          keyboardType: TextInputType.multiline,
                          textCapitalization: TextCapitalization.sentences,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.55,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Start writing.',
                            filled: false,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 16),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            hintStyle: theme.textTheme.bodyLarge?.copyWith(
                              color: scheme.onSurfaceVariant
                                  .withValues(alpha: 0.55),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  border: Border(
                    top: BorderSide(color: scheme.outlineVariant),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.text_fields_rounded,
                            size: 15,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _wordLabel(),
                            style: theme.textTheme.labelSmall,
                          ),
                          if (_pinned) ...<Widget>[
                            const Spacer(),
                            Icon(
                              Icons.push_pin_rounded,
                              size: 14,
                              color: scheme.secondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Pinned',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.secondary,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: _save,
                        icon: const Icon(Icons.check_rounded, size: 21),
                        label: const Text('Save note'),
                      ),
                    ],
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

class _TintDot extends StatelessWidget {
  const _TintDot({
    required this.tint,
    required this.selected,
    required this.onTap,
  });

  final NoteTint tint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final NoteTintColors colors = NoteTintColors.of(context, tint);
    final String label = '${NoteTintColors.label(tint)} tone';

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: colors.rule,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? scheme.onSurface : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Color(0xFF231A10),
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
