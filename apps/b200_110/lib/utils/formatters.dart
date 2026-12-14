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

String formatWorkoutDate(DateTime date) {
  final int hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final String minute = date.minute.toString().padLeft(2, '0');
  final String period = date.hour < 12 ? 'AM' : 'PM';
  return '${_months[date.month - 1]} ${date.day} · $hour:$minute $period';
}

String formatWeight(double weight) {
  if (weight <= 0) return 'BW';
  if (weight == weight.roundToDouble()) return '${weight.toInt()} kg';
  return '${weight.toStringAsFixed(1)} kg';
}

String formatVolume(double volume) {
  if (volume >= 10000) return '${(volume / 1000).round()}k';
  if (volume >= 1000) return '${(volume / 1000).toStringAsFixed(1)}k';
  return volume.toStringAsFixed(0);
}

String weightToInput(double weight) {
  if (weight == weight.roundToDouble()) return weight.toInt().toString();
  return weight.toStringAsFixed(1);
}

int parseReps(String raw) => int.tryParse(raw.trim()) ?? 0;

double parseWeight(String raw) {
  final String normalized = raw.trim().replaceAll(',', '.');
  final double? value = double.tryParse(normalized);
  if (value == null || value < 0) return 0;
  return value;
}
