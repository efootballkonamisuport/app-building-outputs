const List<String> weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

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

const List<String> weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

String formatLongDate(DateTime date) {
  final weekday = weekdayNames[date.weekday - 1];
  final month = monthNames[date.month - 1];
  return '$weekday, $month ${date.day}';
}

String weekdayInitial(DateTime date) => weekdayInitials[date.weekday - 1];

String shortWeekday(DateTime date) {
  final name = weekdayNames[date.weekday - 1];
  return name.substring(0, 3);
}
