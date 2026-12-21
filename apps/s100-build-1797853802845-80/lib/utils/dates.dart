const List<String> _weekdaysLong = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdaysShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _monthsShort = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String dayKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

String weekdayLong(DateTime date) => _weekdaysLong[date.weekday - 1];

String weekdayShort(DateTime date) => _weekdaysShort[date.weekday - 1];

String friendlyDate(DateTime date) =>
    '${weekdayLong(date)}, ${_monthsShort[date.month - 1]} ${date.day}';

String greetingForHour(int hour) {
  if (hour < 12) {
    return 'Good morning';
  }
  if (hour < 17) {
    return 'Good afternoon';
  }
  return 'Good evening';
}

List<DateTime> lastSevenDays([DateTime? now]) {
  final DateTime end = dateOnly(now ?? DateTime.now());
  return List<DateTime>.generate(
    7,
    (int index) => end.subtract(Duration(days: 6 - index)),
  );
}
