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

const List<String> _shortWeekdays = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _narrowWeekdays = <String>[
  'M',
  'T',
  'W',
  'T',
  'F',
  'S',
  'S',
];

String fullDateLabel(DateTime date) {
  return '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}';
}

String weekdayShort(DateTime date) => _shortWeekdays[date.weekday - 1];

String weekdayNarrow(DateTime date) => _narrowWeekdays[date.weekday - 1];

String checklistMessage(int done, int total) {
  if (total == 0) {
    return 'Add one small habit to begin.';
  }
  if (done == 0) {
    return 'A fresh start is one tap away.';
  }
  if (done == total) {
    return 'Every habit is checked off. Nicely done.';
  }
  final remaining = total - done;
  return '$remaining ${remaining == 1 ? 'habit' : 'habits'} left for today.';
}
