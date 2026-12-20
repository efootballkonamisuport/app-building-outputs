const List<String> _weekdays = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _months = <String>[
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

String longDate(DateTime date) {
  final String weekday = _weekdays[date.weekday - 1];
  final String month = _months[date.month - 1];
  return '$weekday, $month ${date.day}';
}

String shortWeekday(DateTime date) {
  final String weekday = _weekdays[date.weekday - 1];
  return weekday.substring(0, 3);
}

String shortDate(DateTime date) {
  final String month = _months[date.month - 1];
  return '${month.substring(0, 3)} ${date.day}';
}

String habitCountLabel(int count) => count == 1 ? '1 habit' : '$count habits';

String streakLabel(int streak) => streak == 0
    ? 'No streak yet'
    : '$streak day${streak == 1 ? '' : 's'} in a row';
