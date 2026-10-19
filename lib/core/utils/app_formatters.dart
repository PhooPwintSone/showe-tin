import 'package:intl/intl.dart';

abstract final class AppFormatters {
  static final NumberFormat _mmk = NumberFormat('#,##0', 'en_US');
  static final NumberFormat _usd = NumberFormat.currency(
    locale: 'en_US',
    symbol: r'$',
    decimalDigits: 0,
  );
  static final DateFormat _timestamp = DateFormat('d MMM y · h:mm a');

  static String mmk(num value) => '${_mmk.format(value)} MMK';

  static String usd(num value) => _usd.format(value);

  static String price(num value, String currency) {
    return currency.toUpperCase() == 'USD' ? usd(value) : mmk(value);
  }

  static String signedPrice(num value, String currency) {
    final prefix = value > 0 ? '+' : '';
    return '$prefix${price(value, currency)}';
  }

  static String signedPercent(num value) {
    final prefix = value > 0 ? '+' : '';
    return '$prefix${value.toStringAsFixed(2)}%';
  }

  static String timestamp(DateTime value) => _timestamp.format(value);

  static String weightNumber(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }
}
