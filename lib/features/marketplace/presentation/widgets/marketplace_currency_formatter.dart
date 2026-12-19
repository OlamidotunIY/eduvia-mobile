import 'package:intl/intl.dart';

String formatMinorCurrency(int minorAmount, String currency) {
  final code = currency.trim().toUpperCase();
  final major = minorAmount / 100.0;
  try {
    return NumberFormat.simpleCurrency(
      name: code.isEmpty ? 'USD' : code,
      decimalDigits: minorAmount % 100 == 0 ? 0 : 2,
    ).format(major);
  } on Object {
    final amountText = minorAmount % 100 == 0
        ? major.toStringAsFixed(0)
        : major.toStringAsFixed(2);
    return '$code $amountText'.trim();
  }
}

String formatBillingInterval(String interval) {
  return switch (interval.toLowerCase()) {
    'monthly' => 'month',
    'quarterly' => 'quarter',
    'annually' || 'yearly' => 'year',
    _ => interval.toLowerCase(),
  };
}
