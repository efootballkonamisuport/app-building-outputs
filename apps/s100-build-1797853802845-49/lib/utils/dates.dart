String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime startOfDay(DateTime date) => DateTime(date.year, date.month, date.day);

const List<String> monthNames = <String>[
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

const List<String> weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String longDate(DateTime date) {
  return '${weekdayNames[date.weekday - 1]}, ${monthNames[date.month - 1]} ${date.day}';
}

String shortWeekday(DateTime date) {
  return weekdayNames[date.weekday - 1].substring(0, 3);
}

String compactDate(DateTime date) {
  final month = monthNames[date.month - 1].substring(0, 3);
  return '${shortWeekday(date)}, $month ${date.day}';
}

String relativeDay(DateTime date, DateTime today) {
  final difference = startOfDay(today).difference(startOfDay(date)).inDays;
  if (difference == 0) {
    return 'Today';
  }
  if (difference == 1) {
    return 'Yesterday';
  }
  return shortWeekday(date);
}
