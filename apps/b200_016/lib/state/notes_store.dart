import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  NotesStore() {
    _seed();
  }

  final List<Note> _notes = <Note>[];

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  int get count => _notes.length;

  int get favoriteCount => _notes.where((Note note) => note.isFavorite).length;

  void _seed() {
    final DateTime now = DateTime.now();
    _notes.addAll(<Note>[
      Note(
        id: 'welcome',
        title: 'Welcome to your notes',
        body:
            'Tap the pencil button to write something. Swipe a note to delete it, '
            'or tap the star to pin it to the top.',
        createdAt: now.subtract(const Duration(minutes: 5)),
        isFavorite: true,
      ),
      Note(
        id: 'ideas',
        title: 'Ideas',
        body: 'A tiny list of things worth remembering.',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
    ]);
  }

  void add(Note note) {
    _notes.insert(0, note);
    _sort();
    notifyListeners();
  }

  void update(Note note) {
    final int index = _notes.indexWhere((Note item) => item.id == note.id);
    if (index == -1) {
      return;
    }
    _notes[index] = note;
    _sort();
    notifyListeners();
  }

  void delete(String id) {
    _notes.removeWhere((Note note) => note.id == id);
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final int index = _notes.indexWhere((Note note) => note.id == id);
    if (index == -1) {
      return;
    }
    final Note note = _notes[index];
    _notes[index] = note.copyWith(isFavorite: !note.isFavorite);
    _sort();
    notifyListeners();
  }

  void _sort() {
    _notes.sort((Note a, Note b) {
      if (a.isFavorite != b.isFavorite) {
        return a.isFavorite ? -1 : 1;
      }
      return b.createdAt.compareTo(a.createdAt);
    });
  }
}
