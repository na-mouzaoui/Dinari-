import 'package:flutter/services.dart';

import 'money.dart';

/// Garde les chiffres et la virgule, et groupe les milliers avec une espace fine.
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var cleaned = newValue.text.replaceAll(RegExp(r'[^0-9,.]'), '');
    if (cleaned.isEmpty) {
      return const TextEditingValue();
    }
    final parts = cleaned.split(RegExp(r'[,.]'));
    final integerPart = parts.first;
    var decimals = parts.length > 1 ? parts.sublist(1).join() : null;
    if (decimals != null && decimals.length > 2) {
      decimals = decimals.substring(0, 2);
    }
    final whole = integerPart.isEmpty ? '0' : integerPart;
    final cents = int.tryParse(whole) ?? 0;
    final buffer = StringBuffer(_groupDigits(cents.toString()));
    if (decimals != null) {
      buffer.write(',');
      buffer.write(decimals);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  String _groupDigits(String digits) {
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('\u202F');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}

/// Formate un montant déjà saisi pour le pré-remplissage d'un champ.
String prefillAmount(int cents) => formatCentsPlain(cents);
