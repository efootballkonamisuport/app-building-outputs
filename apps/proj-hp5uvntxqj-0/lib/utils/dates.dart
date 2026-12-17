const List<String> _weekdayNames = <String>[
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const List<String> _weekdayShortNames = <String>[
  'ن',
  'ث',
  'ر',
  'خ',
  'ج',
  'س',
  'ح',
];

const List<String> _monthNames = <String>[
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

String dayKey(DateTime date) {
  final String year = date.year.toString().padLeft(4, '0');
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime startOfWeek(DateTime date) {
  final DateTime day = dateOnly(date);
  return day.subtract(Duration(days: day.weekday - 1));
}

String weekdayName(int weekday) => _weekdayNames[weekday - 1];

String weekdayShortName(int weekday) => _weekdayShortNames[weekday - 1];

String monthName(int month) => _monthNames[month - 1];

String formatFullDate(DateTime date) =>
    '${weekdayName(date.weekday)}، ${date.day} ${monthName(date.month)}';

String greetingFor(DateTime date) {
  if (date.hour < 12) {
    return 'صباح الخير';
  }
  if (date.hour < 18) {
    return 'مساء النور';
  }
  return 'مساء الخير';
}
