import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];
  int _nextId = 1;

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  int get count => _notes.length;

  void addNote({required String title, required String body}) {
    _notes.insert(
      0,
      Note(
        id: 'note-${_nextId++}',
        title: title,
        body: body,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateNote(String id, {required String title, required String body}) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) return;
    final existing = _notes[index];
    _notes[index] = Note(
      id: existing.id,
      title: title,
      body: body,
      createdAt: existing.createdAt,
    );
    notifyListeners();
  }

  void deleteNote(String id) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) return;
    _notes.removeAt(index);
    notifyListeners();
  }
}
