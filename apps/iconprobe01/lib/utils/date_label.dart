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

String editedLabel(DateTime when, {DateTime? now}) {
  final DateTime current = now ?? DateTime.now();
  final Duration diff = current.difference(when);

  if (diff.inMinutes < 1) {
    return 'Edited just now';
  }
  if (diff.inMinutes < 60) {
    return 'Edited ${diff.inMinutes}m ago';
  }
  if (diff.inHours < 24) {
    return 'Edited ${diff.inHours}h ago';
  }
  if (diff.inDays == 1) {
    return 'Edited yesterday';
  }
  if (diff.inDays < 7) {
    return 'Edited ${diff.inDays}d ago';
  }
  return 'Edited ${_months[when.month - 1]} ${when.day}';
}

String greetingFor(DateTime when) {
  final int hour = when.hour;
  if (hour < 5) {
    return 'A quiet hour';
  }
  if (hour < 12) {
    return 'Good morning';
  }
  if (hour < 18) {
    return 'Good afternoon';
  }
  return 'Good evening';
}
