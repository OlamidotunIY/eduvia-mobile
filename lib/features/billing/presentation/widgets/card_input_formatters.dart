import 'package:flutter/services.dart';

/// Formats a card number as groups of 4 digits up to 19 digits while
/// preserving the cursor relative to the typed digits.
class CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final clamped = digits.length > 19 ? digits.substring(0, 19) : digits;

    final buffer = StringBuffer();
    for (var i = 0; i < clamped.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(clamped[i]);
    }
    final formatted = buffer.toString();

    final rawSelectionEnd = newValue.selection.end.clamp(0, newValue.text.length);
    final digitsBeforeCursor = newValue.text
        .substring(0, rawSelectionEnd)
        .replaceAll(RegExp(r'\D'), '')
        .length
        .clamp(0, clamped.length);

    var offset = 0;
    var seenDigits = 0;
    while (offset < formatted.length && seenDigits < digitsBeforeCursor) {
      if (formatted[offset] != ' ') {
        seenDigits++;
      }
      offset++;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

/// Formats card expiration input as `MM/YY` up to 4 digits.
class CardExpiryInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final clamped = digits.length > 4 ? digits.substring(0, 4) : digits;

    final formatted = clamped.length > 2
        ? '${clamped.substring(0, 2)}/${clamped.substring(2)}'
        : clamped;

    final rawSelectionEnd = newValue.selection.end.clamp(0, newValue.text.length);
    final digitsBeforeCursor = newValue.text
        .substring(0, rawSelectionEnd)
        .replaceAll(RegExp(r'\D'), '')
        .length
        .clamp(0, clamped.length);

    var offset = 0;
    var seenDigits = 0;
    while (offset < formatted.length && seenDigits < digitsBeforeCursor) {
      if (formatted[offset] != '/') {
        seenDigits++;
      }
      offset++;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

String? detectCardBrandLabel(String rawNumber) {
  final digits = rawNumber.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return null;
  if (digits.startsWith('4')) return 'Visa';
  if (RegExp(r'^(5[1-5]|2[2-7])').hasMatch(digits)) return 'Mastercard';
  if (RegExp(r'^3[47]').hasMatch(digits)) return 'Amex';
  if (RegExp(r'^(506|650)').hasMatch(digits)) return 'Verve';
  if (RegExp(r'^(6011|65|64[4-9])').hasMatch(digits)) return 'Discover';
  return null;
}

bool isValidLuhnCardNumber(String rawNumber) {
  final digits = rawNumber.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 13 || digits.length > 19) return false;

  var sum = 0;
  var alternate = false;
  for (var i = digits.length - 1; i >= 0; i--) {
    var n = int.parse(digits[i]);
    if (alternate) {
      n *= 2;
      if (n > 9) n -= 9;
    }
    sum += n;
    alternate = !alternate;
  }
  return sum % 10 == 0;
}

({int month, int year})? parseCardExpiry(String text) {
  final digits = text.replaceAll(RegExp(r'\D'), '');
  if (digits.length != 4) return null;

  final month = int.tryParse(digits.substring(0, 2));
  final yy = int.tryParse(digits.substring(2, 4));
  if (month == null || yy == null || month < 1 || month > 12) return null;

  final year = 2000 + yy;
  final now = DateTime.now();
  if (year < now.year || (year == now.year && month < now.month)) {
    return null;
  }

  return (month: month, year: year);
}
