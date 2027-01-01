const List<String> _weekdays = <String>[
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const List<String> _months = <String>[
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

const Map<int, String> _arabicDigits = <int, String>{
  0x30: '٠',
  0x31: '١',
  0x32: '٢',
  0x33: '٣',
  0x34: '٤',
  0x35: '٥',
  0x36: '٦',
  0x37: '٧',
  0x38: '٨',
  0x39: '٩',
};

const Map<int, int> _letterMap = <int, int>{
  0x0622: 0x0627,
  0x0623: 0x0627,
  0x0625: 0x0627,
  0x0671: 0x0627,
  0x0629: 0x0647,
  0x0649: 0x064A,
  0x0624: 0x0648,
  0x0626: 0x064A,
};

String toArabicDigits(Object value) {
  final buffer = StringBuffer();
  for (final rune in value.toString().runes) {
    buffer.write(_arabicDigits[rune] ?? String.fromCharCode(rune));
  }
  return buffer.toString();
}

String normalizeArabic(String input) {
  final buffer = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    if (rune >= 0x064B && rune <= 0x065F) continue;
    if (rune == 0x0640 || rune == 0x0670) continue;
    buffer.writeCharCode(_letterMap[rune] ?? rune);
  }
  return buffer.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
}

String formatFullDate(DateTime date) {
  final local = date.toLocal();
  return '${_weekdays[local.weekday - 1]}، ${toArabicDigits(local.day)} ${_months[local.month - 1]}';
}

String formatRelative(DateTime date, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final diff = reference.difference(date);
  if (diff.isNegative || diff.inMinutes < 1) return 'الآن';

  if (diff.inMinutes < 60) {
    final minutes = diff.inMinutes;
    if (minutes == 1) return 'قبل دقيقة';
    if (minutes == 2) return 'قبل دقيقتين';
    if (minutes <= 10) return 'قبل ${toArabicDigits(minutes)} دقائق';
    return 'قبل ${toArabicDigits(minutes)} دقيقة';
  }

  if (diff.inHours < 24) {
    final hours = diff.inHours;
    if (hours == 1) return 'قبل ساعة';
    if (hours == 2) return 'قبل ساعتين';
    if (hours <= 10) return 'قبل ${toArabicDigits(hours)} ساعات';
    return 'قبل ${toArabicDigits(hours)} ساعة';
  }

  if (diff.inDays == 1) return 'أمس';
  if (diff.inDays == 2) return 'قبل يومين';
  if (diff.inDays <= 10) return 'قبل ${toArabicDigits(diff.inDays)} أيام';
  if (diff.inDays < 30) return 'قبل ${toArabicDigits(diff.inDays)} يومًا';

  final local = date.toLocal();
  final month = _months[local.month - 1];
  if (local.year == reference.year) {
    return '${toArabicDigits(local.day)} $month';
  }
  return '${toArabicDigits(local.day)} $month ${toArabicDigits(local.year)}';
}

String notesCountLabel(int count) {
  if (count <= 0) return 'لا ملاحظات';
  if (count == 1) return 'ملاحظة واحدة';
  if (count == 2) return 'ملاحظتان';
  if (count <= 10) return '${toArabicDigits(count)} ملاحظات';
  return '${toArabicDigits(count)} ملاحظة';
}
