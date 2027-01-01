import 'package:flutter/foundation.dart';

import '../models/note.dart';
import '../utils/arabic_text.dart';

class NoteStore extends ChangeNotifier {
  NoteStore({List<Note>? initialNotes}) : _notes = initialNotes ?? _seedNotes();

  final List<Note> _notes;
  String? _selectedCategoryId;
  String _query = '';

  String? get selectedCategoryId => _selectedCategoryId;
  String get query => _query;
  bool get isFiltering =>
      _selectedCategoryId != null || _query.trim().isNotEmpty;

  int get totalCount => _notes.length;
  int get pinnedCount => _notes.where((note) => note.pinned).length;

  int countForCategory(String? categoryId) {
    if (categoryId == null) return _notes.length;
    return _notes.where((note) => note.categoryId == categoryId).length;
  }

  List<Note> get visibleNotes {
    final normalizedQuery = normalizeArabic(_query);
    final normalizedCategoryFilter = _selectedCategoryId;
    final result = <Note>[];

    for (final note in _notes) {
      if (normalizedCategoryFilter != null &&
          note.categoryId != normalizedCategoryFilter) {
        continue;
      }
      if (normalizedQuery.isNotEmpty) {
        final categoryLabel = normalizeArabic(
          categoryById(note.categoryId).label,
        );
        final matches = normalizeArabic(note.title).contains(normalizedQuery) ||
            normalizeArabic(note.body).contains(normalizedQuery) ||
            categoryLabel.contains(normalizedQuery);
        if (!matches) continue;
      }
      result.add(note);
    }

    result.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return result;
  }

  void setCategory(String? categoryId) {
    if (_selectedCategoryId == categoryId) return;
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void clearFilters() {
    if (!isFiltering) return;
    _selectedCategoryId = null;
    _query = '';
    notifyListeners();
  }

  void togglePinned(String id) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) return;
    final note = _notes[index];
    _notes[index] = note.copyWith(pinned: !note.pinned);
    notifyListeners();
  }

  void upsert(Note note) {
    final index = _notes.indexWhere((item) => item.id == note.id);
    if (index == -1) {
      _notes.add(note);
    } else {
      _notes[index] = note;
    }
    notifyListeners();
  }

  Note? delete(String id) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) return null;
    final removed = _notes.removeAt(index);
    notifyListeners();
    return removed;
  }

  static List<Note> _seedNotes() {
    final now = DateTime.now();
    return <Note>[
      Note(
        id: 'seed-math-derivatives',
        title: 'مشتقة الدالة والقاعدة العامة',
        body: 'إذا كانت د(س) = سⁿ فإن د′(س) = ن × س^(ن−1).\n'
            '• مشتقة العدد الثابت تساوي صفرًا.\n'
            '• مشتقة مجموع دالتين تساوي مجموع مشتقتيهما.\n'
            '• مشتقة الجيب هي جتا، ومشتقة جتا هي سالب جا.',
        categoryId: 'math',
        pinned: true,
        createdAt: now.subtract(const Duration(days: 1, hours: 4)),
        updatedAt: now.subtract(const Duration(minutes: 45)),
      ),
      Note(
        id: 'seed-physics-newton',
        title: 'قوانين نيوتن للحركة',
        body:
            '١. الجسم الساكن يبقى ساكنًا، والمتحرك يبقى متحركًا بسرعة ثابتة ما لم تؤثر عليه قوة محصلة.\n'
            '٢. القوة المحصلة = الكتلة × التسارع.\n'
            '٣. لكل فعل رد فعل مساوٍ له في المقدار ومضاد له في الاتجاه.',
        categoryId: 'physics',
        pinned: true,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      Note(
        id: 'seed-arabic-mudari',
        title: 'علامات إعراب الفعل المضارع',
        body: 'يُرفع المضارع بالضمة إذا تجرد من النواصب والجوازم.\n'
            'يُنصب بالفتحة بعد أن، ولن، وكي.\n'
            'يُجزم بالسكون بعد لم، ولما، ولام الأمر.\n'
            'ويُبنى على السكون إذا اتصلت به نون النسوة.',
        categoryId: 'arabic',
        pinned: false,
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(days: 1, hours: 2)),
      ),
      Note(
        id: 'seed-biology-cell',
        title: 'الخلية: وحدة بناء الكائن الحي',
        body: 'الخلية هي أصغر وحدة قادرة على أداء وظائف الحياة.\n'
            '• النواة تحمل المادة الوراثية وتنظم نشاط الخلية.\n'
            '• الميتوكوندريا تنتج الطاقة اللازمة للعمليات الحيوية.\n'
            '• الخلية النباتية لها جدار خلوي وبلاستيدات خضراء، بخلاف الخلية الحيوانية.',
        categoryId: 'biology',
        pinned: false,
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 2, hours: 4)),
      ),
      Note(
        id: 'seed-other-plan',
        title: 'خطة المراجعة قبل الاختبار',
        body: '• قسّم المادة إلى جلسات قصيرة لا تتجاوز ٢٥ دقيقة.\n'
            '• ابدأ بما فهمته سابقًا ثم انتقل إلى النقاط الصعبة.\n'
            '• راجع المثبت للمراجعة قبل النوم بيومين من الاختبار.\n'
            '• اختبر نفسك بأسئلة قصيرة بدل إعادة القراءة فقط.',
        categoryId: 'other',
        pinned: false,
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(days: 3, hours: 1)),
      ),
      Note(
        id: 'seed-history-ww1',
        title: 'أسباب الحرب العالمية الأولى',
        body: '• التنافس الاستعماري على الأسواق والموارد.\n'
            '• التحالفات العسكرية بين دول أوروبا.\n'
            '• السباق نحو التسلح.\n'
            '• اغتيال ولي عهد النمسا في سراييفو كان الشرارة المباشرة.',
        categoryId: 'history',
        pinned: false,
        createdAt: now.subtract(const Duration(days: 8)),
        updatedAt: now.subtract(const Duration(days: 5)),
      ),
    ];
  }
}
