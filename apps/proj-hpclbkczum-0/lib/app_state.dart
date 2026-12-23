import 'package:flutter/foundation.dart';

import 'models.dart';

class ReflectionState extends ChangeNotifier {
  ReflectionState() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _entries = [
      JournalEntry(
        id: 'seed-1',
        text: 'كتبت اليوم ما أثقل صدري، ثم أدركت أن الاعتراف بالوجع أول خطوة نحو الهدوء.',
        mood: Mood.sad,
        createdAt: today.add(Duration(hours: now.hour, minutes: now.minute)),
      ),
      JournalEntry(
        id: 'seed-2',
        text: 'خذلان شخص لا يُلغي كل ما فيّ من خير. سأعطي الثقة لمن يستحقها، خطوةً خطوة.',
        mood: Mood.hopeful,
        createdAt: today
            .subtract(const Duration(days: 1))
            .add(const Duration(hours: 20, minutes: 15)),
      ),
      JournalEntry(
        id: 'seed-3',
        text: 'امتنان لصديقة سألت عني دون أن أطلب. الإحسان الصغير يترك أثراً كبيراً.',
        mood: Mood.calm,
        createdAt: today
            .subtract(const Duration(days: 3))
            .add(const Duration(hours: 18, minutes: 30)),
      ),
    ];
  }

  late List<JournalEntry> _entries;
  Mood? _checkInMood;
  int _promptOffset = 0;
  int _nextEntryNumber = 1;
  int _calmSessions = 0;
  int _calmBreaths = 0;
  final Set<String> _savedGuidanceIds = <String>{};

  List<JournalEntry> get entries => List.unmodifiable(_entries);

  Mood? get checkInMood => _checkInMood;

  int get calmSessions => _calmSessions;

  int get calmBreaths => _calmBreaths;

  String get todayPrompt {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    return dailyPrompts[(dayOfYear + _promptOffset) % dailyPrompts.length];
  }

  bool isGuidanceSaved(String id) => _savedGuidanceIds.contains(id);

  void setCheckIn(Mood mood) {
    if (_checkInMood == mood) {
      return;
    }
    _checkInMood = mood;
    notifyListeners();
  }

  void showAnotherPrompt() {
    _promptOffset = (_promptOffset + 1) % dailyPrompts.length;
    notifyListeners();
  }

  JournalEntry addEntry({
    required String text,
    required Mood mood,
    String? source,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(text, 'text', 'Entry text cannot be empty');
    }
    final entry = JournalEntry(
      id: 'entry-${_nextEntryNumber++}',
      text: trimmed,
      mood: mood,
      createdAt: DateTime.now(),
      source: source,
    );
    _entries.insert(0, entry);
    notifyListeners();
    return entry;
  }

  JournalEntry? removeEntry(String id) {
    final index = _entries.indexWhere((entry) => entry.id == id);
    if (index == -1) {
      return null;
    }
    final removed = _entries.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreEntry(JournalEntry entry) {
    if (_entries.any((item) => item.id == entry.id)) {
      return;
    }
    _entries.add(entry);
    _entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
  }

  bool saveGuidance(GuidanceCase item) {
    if (_savedGuidanceIds.contains(item.id)) {
      return false;
    }
    final steps = item.steps.map((step) => '• $step').join('\n');
    final text =
        '${item.reframe}\n\nخطوات عملية:\n$steps\n\nما يستحق أن يبقى: ${item.keep}';
    _savedGuidanceIds.add(item.id);
    _entries.insert(
      0,
      JournalEntry(
        id: 'entry-${_nextEntryNumber++}',
        text: text,
        mood: item.mood,
        createdAt: DateTime.now(),
        source: 'بوصلة الناس: ${item.title}',
      ),
    );
    notifyListeners();
    return true;
  }

  void recordCalmSession() {
    _calmSessions += 1;
    _calmBreaths += 3;
    notifyListeners();
  }
}
