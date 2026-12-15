import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  NotesStore._(List<Note> notes) : _notes = notes;

  factory NotesStore.seeded() {
    final DateTime now = DateTime.now();
    return NotesStore._(<Note>[
      Note(
        id: 'seed-groceries',
        title: 'Weekend groceries',
        body: 'Oat milk, lemons, sourdough, olive oil, a bunch of parsley, '
            'and something sweet for Sunday.',
        tint: NoteTint.sage,
        pinned: true,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(hours: 5)),
      ),
      Note(
        id: 'seed-lighting',
        title: 'Studio lighting ideas',
        body: 'Try the lamp behind a sheet of tracing paper for a soft edge. '
            'Keep the key light low and warm, then let the shadow do the rest.',
        tint: NoteTint.amber,
        pinned: false,
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 1, hours: 3)),
      ),
      Note(
        id: 'seed-books',
        title: 'Books to read next',
        body: 'The Creative Act, A Pattern Language, and that short history '
            'of colour the shop keeps recommending.',
        tint: NoteTint.paper,
        pinned: false,
        createdAt: now.subtract(const Duration(days: 9)),
        updatedAt: now.subtract(const Duration(days: 6)),
      ),
      Note(
        id: 'seed-thanks',
        title: 'Thank you note',
        body: 'Tell Mara the studio day changed how I think about light. '
            'Send it before Thursday.',
        tint: NoteTint.rose,
        pinned: false,
        createdAt: now.subtract(const Duration(days: 12)),
        updatedAt: now.subtract(const Duration(days: 11)),
      ),
    ]);
  }

  final List<Note> _notes;
  int _counter = 0;

  List<Note> get notes {
    final List<Note> sorted = List<Note>.of(_notes)
      ..sort((Note a, Note b) {
        if (a.pinned != b.pinned) {
          return a.pinned ? -1 : 1;
        }
        return b.updatedAt.compareTo(a.updatedAt);
      });
    return List<Note>.unmodifiable(sorted);
  }

  int get count => _notes.length;
  int get pinnedCount => _notes.where((Note n) => n.pinned).length;

  Note? findById(String id) {
    for (final Note note in _notes) {
      if (note.id == id) {
        return note;
      }
    }
    return null;
  }

  Note addNote({
    required String title,
    required String body,
    required NoteTint tint,
    required bool pinned,
  }) {
    final DateTime now = DateTime.now();
    _counter += 1;
    final Note note = Note(
      id: 'note-${now.microsecondsSinceEpoch}-$_counter',
      title: title,
      body: body,
      tint: tint,
      pinned: pinned,
      createdAt: now,
      updatedAt: now,
    );
    _notes.add(note);
    notifyListeners();
    return note;
  }

  void updateNote(Note note) {
    final int index = _notes.indexWhere((Note n) => n.id == note.id);
    if (index == -1) {
      return;
    }
    _notes[index] = note;
    notifyListeners();
  }

  void deleteNote(String id) {
    final int index = _notes.indexWhere((Note n) => n.id == id);
    if (index == -1) {
      return;
    }
    _notes.removeAt(index);
    notifyListeners();
  }

  void restoreNote(Note note) {
    if (_notes.any((Note n) => n.id == note.id)) {
      return;
    }
    _notes.add(note);
    notifyListeners();
  }

  void togglePin(String id) {
    final int index = _notes.indexWhere((Note n) => n.id == id);
    if (index == -1) {
      return;
    }
    final Note note = _notes[index];
    _notes[index] = note.copyWith(
      pinned: !note.pinned,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }
}
