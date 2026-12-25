const List<String> _arabicDigits = [
  '٠',
  '١',
  '٢',
  '٣',
  '٤',
  '٥',
  '٦',
  '٧',
  '٨',
  '٩',
];

/// Turns any Latin digits inside [value] into Arabic-Indic digits.
String arDigits(Object value) {
  final source = value.toString();
  final buffer = StringBuffer();
  for (final rune in source.runes) {
    final char = String.fromCharCode(rune);
    final code = rune - 48;
    if (code >= 0 && code <= 9) {
      buffer.write(_arabicDigits[code]);
    } else {
      buffer.write(char);
    }
  }
  return buffer.toString();
}

/// Compact Arabic count: ٨٤٢ / ١٫٣ ألف.
String compactCount(int value) {
  if (value < 1000) return arDigits(value);
  final thousands = value / 1000;
  if (thousands >= 10) return '${arDigits(thousands.round())} ألف';
  return '${arDigits(thousands.toStringAsFixed(1)).replaceAll('.', '٫')} ألف';
}
