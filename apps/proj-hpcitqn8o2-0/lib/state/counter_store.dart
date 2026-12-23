import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/day_counter.dart';

typedef RemovedCounter = ({int index, DayCounter item});

class CounterStore extends ChangeNotifier {
  CounterStore({
    List<DayCounter> initial = const <DayCounter>[],
    int nextId = 1,
  }) : _counters = <DayCounter>[...initial],
       _nextId = nextId;

  factory CounterStore.seeded({bool arabic = false, DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    DateTime shifted(int days) {
      return DateTime(today.year, today.month, today.day + days);
    }

    final counters = <DayCounter>[
      DayCounter(
        id: 'seed_sara',
        title: arabic ? 'سارة' : 'Sara',
        kind: CounterKind.person,
        mode: CountingMode.since,
        anchorDate: shifted(-128),
        emoji: '👩',
        accent: 1,
        createdAt: today,
        note: arabic ? 'اليوم الذي التقينا فيه' : 'The day we first met',
      ),
      DayCounter(
        id: 'seed_university',
        title: arabic ? 'بداية الجامعة' : 'University',
        kind: CounterKind.event,
        mode: CountingMode.since,
        anchorDate: shifted(-365),
        emoji: '🎓',
        accent: 0,
        createdAt: today,
        note: arabic ? 'حيث بدأ كل شيء' : 'Where it all began',
      ),
      DayCounter(
        id: 'seed_trip',
        title: arabic ? 'رحلة إلى اليابان' : 'Trip to Japan',
        kind: CounterKind.event,
        mode: CountingMode.until,
        anchorDate: shifted(36),
        emoji: '✈️',
        accent: 2,
        createdAt: today,
        note: arabic ? 'التذاكر جاهزة' : 'Tickets are booked',
      ),
    ];

    return CounterStore(initial: counters, nextId: 100);
  }

  final List<DayCounter> _counters;
  int _nextId;

  UnmodifiableListView<DayCounter> get counters =>
      UnmodifiableListView<DayCounter>(_counters);

  DayCounter? findById(String id) {
    for (final counter in _counters) {
      if (counter.id == id) return counter;
    }
    return null;
  }

  String createId() => 'counter_${_nextId++}';

  void add(DayCounter counter) {
    _counters.insert(0, counter);
    notifyListeners();
  }

  void insertAt(int index, DayCounter counter) {
    final safeIndex = index < 0
        ? 0
        : (index > _counters.length ? _counters.length : index);
    _counters.insert(safeIndex, counter);
    notifyListeners();
  }

  void update(DayCounter counter) {
    final index = _counters.indexWhere((item) => item.id == counter.id);
    if (index == -1) return;
    _counters[index] = counter;
    notifyListeners();
  }

  RemovedCounter? remove(String id) {
    final index = _counters.indexWhere((item) => item.id == id);
    if (index == -1) return null;
    final item = _counters.removeAt(index);
    notifyListeners();
    return (index: index, item: item);
  }

  DateTime? resetToZero(String id, {DateTime? now}) {
    final index = _counters.indexWhere((item) => item.id == id);
    if (index == -1) return null;
    final counter = _counters[index];
    final oldAnchor = counter.anchorDate;
    _counters[index] = counter.copyWith(
      anchorDate: dateOnly(now ?? DateTime.now()),
    );
    notifyListeners();
    return oldAnchor;
  }

  void restoreAnchor(String id, DateTime anchorDate) {
    final index = _counters.indexWhere((item) => item.id == id);
    if (index == -1) return;
    _counters[index] = _counters[index].copyWith(
      anchorDate: dateOnly(anchorDate),
    );
    notifyListeners();
  }
}
