String twoDigits(int value) => value.toString().padLeft(2, '0');

String dayKey(DateTime date) =>
    '${date.year}-${twoDigits(date.month)}-${twoDigits(date.day)}';

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

const List<String> _weekdaysLong = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _weekdaysShort = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _monthsLong = [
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

String weekdayLong(DateTime date) => _weekdaysLong[date.weekday - 1];

String weekdayShort(DateTime date) => _weekdaysShort[date.weekday - 1];

String monthLong(DateTime date) => _monthsLong[date.month - 1];

String formatFullDate(DateTime date) =>
    '${weekdayLong(date)}, ${monthLong(date)} ${date.day}';
