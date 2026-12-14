const List<String> _months = <String>[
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

String formatDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final difference = today.difference(day).inDays;

  if (difference <= 0) return 'Today';
  if (difference == 1) return 'Yesterday';
  if (difference < 7) return '$difference days ago';
  return '${_months[date.month - 1]} ${date.day}, ${date.year}';
}

String _trimNumber(double value) {
  return value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(1);
}

String formatWeight(double weight) {
  return weight > 0 ? '${_trimNumber(weight)} kg' : 'Bodyweight';
}

String formatVolume(double volume) {
  if (volume <= 0) return '—';
  if (volume >= 1000) return '${_trimNumber(volume / 1000)}k';
  return _trimNumber(volume);
}
