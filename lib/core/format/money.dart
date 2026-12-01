/// Formatage monétaire en dinars algériens : `1 234,56 DA`.
String formatDzd(num amount) => formatCents((amount * 100).round());

String formatCents(int cents) => '${formatCentsPlain(cents)} DA';

/// Montant sans devise, pour les champs de saisie : `1 234,56`.
String formatCentsPlain(int cents) {
  final negative = cents < 0;
  final abs = cents.abs();
  final whole = abs ~/ 100;
  final decimals = (abs % 100).toString().padLeft(2, '0');
  final sign = negative ? '-' : '';
  return '$sign${_group(whole)}$decimals';
}

/// Accepte `1 234,56`, `1234.56`, `1 234` et renvoie des centimes.
int? parseAmountToCents(String input) {
  var cleaned = input
      .replaceAll(RegExp(r'[\s\u202F\u00A0]'), '')
      .replaceAll(RegExp(r'[dD][aA]$'), '')
      .replaceAll(',', '.');
  if (cleaned.isEmpty) return null;
  if (!RegExp(r'^\d+(\.\d{0,2})?$').hasMatch(cleaned)) return null;
  if (cleaned.endsWith('.')) cleaned = cleaned.substring(0, cleaned.length - 1);
  final parts = cleaned.split('.');
  final whole = int.parse(parts[0]);
  final frac = parts.length > 1 ? parts[1].padRight(2, '0') : '00';
  return whole * 100 + int.parse(frac);
}

String _group(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('\u202F');
    buffer.write(digits[i]);
  }
  buffer.write(',');
  return buffer.toString();
}
