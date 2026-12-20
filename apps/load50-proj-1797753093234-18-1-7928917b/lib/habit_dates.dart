DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

String dateKey(DateTime value) {
  final day = dateOnly(value);
  return '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';
}

DateTime dateFromKey(String key) {
  final parts = key.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _shortWeekdayNames = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String weekdayName(DateTime value) => _weekdayNames[value.weekday - 1];

String weekdayShort(DateTime value) => _shortWeekdayNames[value.weekday - 1];

String monthName(DateTime value) => _monthNames[value.month - 1];

String longDate(DateTime value) =>
    '${weekdayName(value)}, ${monthName(value)} ${value.day}';

String relativeDayWord(DateTime date, DateTime today) {
  final difference = dateOnly(today).difference(dateOnly(date)).inDays;
  if (difference == 0) return 'today';
  if (difference == 1) return 'yesterday';
  return weekdayName(date);
}
