import 'package:flutter/foundation.dart';

import '../models/workout.dart';

class WorkoutStore extends ChangeNotifier {
  final List<WorkoutSession> _sessions = <WorkoutSession>[];
  int _idCounter = 0;

  List<WorkoutSession> get sessions => List<WorkoutSession>.unmodifiable(_sessions);

  String _nextId() =>
      'session-${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}';

  void seedDemo() {
    if (_sessions.isNotEmpty) return;
    final now = DateTime.now();

    _sessions.add(
      WorkoutSession(
        id: _nextId(),
        name: 'Push Day',
        date: now,
        exercises: <Exercise>[
          Exercise(
            name: 'Bench Press',
            sets: <WorkoutSet>[
              WorkoutSet(reps: 8, weight: 60, completed: true),
              WorkoutSet(reps: 8, weight: 60, completed: true),
              WorkoutSet(reps: 6, weight: 65),
            ],
          ),
          Exercise(
            name: 'Overhead Press',
            sets: <WorkoutSet>[
              WorkoutSet(reps: 10, weight: 30),
              WorkoutSet(reps: 10, weight: 30),
            ],
          ),
        ],
      ),
    );

    _sessions.add(
      WorkoutSession(
        id: _nextId(),
        name: 'Leg Day',
        date: now.subtract(const Duration(days: 2)),
        exercises: <Exercise>[
          Exercise(
            name: 'Back Squat',
            sets: <WorkoutSet>[
              WorkoutSet(reps: 5, weight: 80, completed: true),
              WorkoutSet(reps: 5, weight: 85),
            ],
          ),
        ],
      ),
    );
  }

  WorkoutSession addSession(String name) {
    final session = WorkoutSession(
      id: _nextId(),
      name: name,
      date: DateTime.now(),
      exercises: <Exercise>[],
    );
    _sessions.insert(0, session);
    notifyListeners();
    return session;
  }

  void removeSession(WorkoutSession session) {
    _sessions.remove(session);
    notifyListeners();
  }

  void addExercise(
    WorkoutSession session,
    String name,
    int reps,
    double weight,
  ) {
    session.exercises.add(
      Exercise(
        name: name,
        sets: <WorkoutSet>[WorkoutSet(reps: reps, weight: weight)],
      ),
    );
    notifyListeners();
  }

  void removeExercise(WorkoutSession session, Exercise exercise) {
    session.exercises.remove(exercise);
    notifyListeners();
  }

  void addSet(Exercise exercise, int reps, double weight) {
    exercise.sets.add(WorkoutSet(reps: reps, weight: weight));
    notifyListeners();
  }

  void removeSet(Exercise exercise, WorkoutSet set) {
    exercise.sets.remove(set);
    notifyListeners();
  }

  void toggleSet(WorkoutSet set) {
    set.completed = !set.completed;
    notifyListeners();
  }
}
