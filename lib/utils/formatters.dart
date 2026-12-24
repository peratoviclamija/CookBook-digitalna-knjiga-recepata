const Map<String, List<String>> _unitForms = {
  'kašika': ['kašika', 'kašike', 'kašika', 'kašike'],
  'kašičica': ['kašičica', 'kašičice', 'kašičica', 'kašičice'],
  'šolja': ['šolja', 'šolje', 'šolja', 'šolje'],
  'prstohvat': ['prstohvat', 'prstohvata', 'prstohvata', 'prstohvata'],
  'šaka': ['šaka', 'šake', 'šaka', 'šake'],
  'vezica': ['vezica', 'vezice', 'vezica', 'vezice'],
};

final Map<double, String> _fractions = {
  0.25: '1/4',
  0.33: '1/3',
  0.5: '1/2',
  0.67: '2/3',
  0.75: '3/4',
};

String? _fractionText(double fraction) {
  for (final entry in _fractions.entries) {
    if ((fraction - entry.key).abs() < 0.02) return entry.value;
  }
  return null;
}

String formatQuantity(double value) {
  final whole = value.floor();
  final fraction = value - whole;
  if (fraction < 0.01) return whole.toString();
  if (fraction > 0.99) return (whole + 1).toString();

  final fractionText = _fractionText(fraction);
  if (fractionText != null) {
    return whole == 0 ? fractionText : '$whole $fractionText';
  }

  final text = value
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
  return text.replaceAll('.', ',');
}

String _unitFor(double quantity, String unit) {
  final forms = _unitForms[unit];
  if (forms == null) return unit;
  if (quantity != quantity.roundToDouble()) return forms[3];

  final n = quantity.toInt().abs();
  final last = n % 10;
  final lastTwo = n % 100;
  if (last == 1 && lastTwo != 11) return forms[0];
  if (last >= 2 && last <= 4 && (lastTwo < 12 || lastTwo > 14)) {
    return forms[1];
  }
  return forms[2];
}

String formatAmount(double quantity, String unit) {
  if (quantity == 0) return unit;
  return '${formatQuantity(quantity)} ${_unitFor(quantity, unit)}';
}

String capitalize(String text) {
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1);
}