const List<String> weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> weekdayInitials = <String>[
  'M',
  'T',
  'W',
  'T',
  'F',
  'S',
  'S'
];

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String relativeDayName(DateTime date, DateTime today) {
  final DateTime a = DateTime.utc(date.year, date.month, date.day);
  final DateTime b = DateTime.utc(today.year, today.month, today.day);
  final int difference = a.difference(b).inDays;
  if (difference == 0) {
    return 'Today';
  }
  if (difference == -1) {
    return 'Yesterday';
  }
  if (difference == 1) {
    return 'Tomorrow';
  }
  return weekdayNames[date.weekday - 1];
}
