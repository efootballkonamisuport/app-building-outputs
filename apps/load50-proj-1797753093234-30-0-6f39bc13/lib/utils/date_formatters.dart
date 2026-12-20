const List<String> _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _months = [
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

String weekdayName(DateTime date) => _weekdays[date.weekday - 1];

String weekdayShort(DateTime date) => weekdayName(date).substring(0, 3);

String monthName(DateTime date) => _months[date.month - 1];

String monthShort(DateTime date) => monthName(date).substring(0, 3);

/// e.g. "Sunday, December 20".
String formatLongDate(DateTime date) {
  return '${weekdayName(date)}, ${monthName(date)} ${date.day}';
}

/// e.g. "December 14 to 20" or "Dec 29 to Jan 4".
String formatDayRange(DateTime start, DateTime end) {
  if (start.year == end.year && start.month == end.month) {
    return '${monthName(start)} ${start.day} to ${end.day}';
  }
  if (start.year == end.year) {
    return '${monthShort(start)} ${start.day} to ${monthShort(end)} ${end.day}';
  }
  return '${monthShort(start)} ${start.day}, ${start.year} to '
      '${monthShort(end)} ${end.day}, ${end.year}';
}
