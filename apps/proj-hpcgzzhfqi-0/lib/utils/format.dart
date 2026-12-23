const List<String> _westernDigits = [
  '0',
  '1',
  '2',
  '3',
  '4',
  '5',
  '6',
  '7',
  '8',
  '9',
];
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

String arNum(Object value) {
  final text = value.toString();
  final buffer = StringBuffer();
  for (final character in text.split('')) {
    final index = _westernDigits.indexOf(character);
    buffer.write(index == -1 ? character : _arabicDigits[index]);
  }
  return buffer.toString();
}

String arPercent(double ratio) {
  final safe = ratio.isNaN ? 0.0 : ratio.clamp(0.0, 1.0);
  return '${arNum((safe * 100).round())}٪';
}

String arDecimal(double value, {int fractionDigits = 1}) {
  return arNum(value.toStringAsFixed(fractionDigits)).replaceAll('.', '٫');
}

String resultCountLabel(int count) {
  if (count == 1) {
    return 'نتيجة واحدة';
  }
  if (count == 2) {
    return 'نتيجتان';
  }
  if (count >= 3 && count <= 10) {
    return '${arNum(count)} نتائج';
  }
  return '${arNum(count)} نتيجة';
}

String chapterOrdinal(int number) {
  const ordinals = [
    'الأول',
    'الثاني',
    'الثالث',
    'الرابع',
    'الخامس',
    'السادس',
    'السابع',
    'الثامن',
    'التاسع',
    'العاشر',
  ];
  if (number >= 1 && number <= ordinals.length) {
    return ordinals[number - 1];
  }
  return arNum(number);
}
