const List<String> _arabicMonths = <String>[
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

const List<String> _weekdayNames = <String>[
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const List<String> _weekdayLetters = <String>['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];

DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime value, int days) =>
    DateTime(value.year, value.month, value.day + days);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String dateKey(DateTime value) {
  final normalized = dateOnly(value);
  final month = normalized.month.toString().padLeft(2, '0');
  final day = normalized.day.toString().padLeft(2, '0');
  return '${normalized.year.toString().padLeft(4, '0')}-$month-$day';
}

String weekdayName(int weekday) => _weekdayNames[weekday - 1];

String weekdayLetter(int weekday) => _weekdayLetters[weekday - 1];

String formatFullArabicDate(DateTime value) =>
    '${weekdayName(value.weekday)}، ${value.day} ${_arabicMonths[value.month - 1]}';

String formatShortArabicDate(DateTime value) =>
    '${value.day} ${_arabicMonths[value.month - 1]}';

String formatWeekdayDate(DateTime value) =>
    '${weekdayName(value.weekday)} ${value.day} ${_arabicMonths[value.month - 1]}';

String formatStreakDays(int count) {
  if (count <= 0) {
    return '0 يوم';
  }
  if (count == 1) {
    return 'يوم واحد';
  }
  if (count == 2) {
    return 'يومان';
  }
  if (count <= 10) {
    return '$count أيام';
  }
  return '$count يوماً';
}
