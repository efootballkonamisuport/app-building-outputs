const List<String> weekdayLong = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> weekdayShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> monthShort = <String>[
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

int dayKey(DateTime date) => date.year * 10000 + date.month * 100 + date.day;

DateTime dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

DateTime utcFromKey(int key) =>
    DateTime.utc(key ~/ 10000, (key ~/ 100) % 100, key % 100);

String formatLongDate(DateTime date) =>
    '${weekdayLong[date.weekday - 1]}, ${monthShort[date.month - 1]} ${date.day}';

String formatShortDate(DateTime date) =>
    '${monthShort[date.month - 1]} ${date.day}';
