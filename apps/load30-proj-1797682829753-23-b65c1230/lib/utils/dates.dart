DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime value, int days) =>
    DateTime(value.year, value.month, value.day + days);

String dateKey(DateTime value) {
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '${value.year.toString().padLeft(4, '0')}-$month-$day';
}

int daysBetween(DateTime a, DateTime b) {
  final ua = DateTime.utc(a.year, a.month, a.day);
  final ub = DateTime.utc(b.year, b.month, b.day);
  return ub.difference(ua).inDays;
}

List<DateTime> lastDays(int count, {DateTime? end}) {
  final today = dateOnly(end ?? DateTime.now());
  return List<DateTime>.generate(
    count,
    (index) => addDays(today, index - (count - 1)),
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

String weekdayLong(DateTime value) => _weekdayNames[value.weekday - 1];

String weekdayShort(DateTime value) => _weekdayNames[value.weekday - 1].substring(0, 3);

String formatFullDate(DateTime value) {
  return '${weekdayLong(value)}, ${_monthNames[value.month - 1]} ${value.day}';
}
