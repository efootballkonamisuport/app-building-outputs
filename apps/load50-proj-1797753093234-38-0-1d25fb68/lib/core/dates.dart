DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

String dayKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

const List<String> weekdayNarrow = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

const List<String> monthNames = [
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

String weekdayNarrowLabel(DateTime date) => weekdayNarrow[(date.weekday - 1) % 7];

String weekdayFullLabel(DateTime date) {
  const names = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  return names[(date.weekday - 1) % 7];
}

String friendlyDate(DateTime date) =>
    '${weekdayFullLabel(date)}, ${monthNames[date.month - 1]} ${date.day}';
