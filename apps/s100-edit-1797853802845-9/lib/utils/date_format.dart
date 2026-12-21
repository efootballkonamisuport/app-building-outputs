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

const List<String> _weekdays = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String monthName(int month) => _months[month - 1];

String weekdayName(DateTime date) => _weekdays[date.weekday - 1];

String weekdayInitial(DateTime date) => _weekdays[date.weekday - 1].substring(0, 1);

String formatFullDate(DateTime date) {
  return '${weekdayName(date)}, ${date.day} ${monthName(date.month)}';
}

String formatWeekRange(List<DateTime> days) {
  final first = days.first;
  final last = days.last;
  if (first.month == last.month) {
    return '${first.day} to ${last.day} ${monthName(last.month)}';
  }
  return '${first.day} ${monthName(first.month)} to ${last.day} ${monthName(last.month)}';
}
