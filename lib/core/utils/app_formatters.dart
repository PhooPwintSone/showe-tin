import 'package:intl/intl.dart';

abstract final class AppFormatters {
  static const List<String> _myanmarDigits = [
    '၀',
    '၁',
    '၂',
    '၃',
    '၄',
    '၅',
    '၆',
    '၇',
    '၈',
    '၉',
  ];

  static final NumberFormat _mmk = NumberFormat('#,##0', 'en_US');
  static final NumberFormat _usd = NumberFormat.currency(
    locale: 'en_US',
    symbol: r'$',
    decimalDigits: 0,
  );
  static final DateFormat _timestamp = DateFormat('d MMM y · h:mm a');
  static final DateFormat _weekday = DateFormat('EEE');
  static final DateFormat _trendDay = DateFormat('EEE, d MMM');

  static String mmk(num value) => '${_mmk.format(value)} MMK';

  static String usd(num value) => _usd.format(value);

  /// Compact MMK label for chart axes, e.g. `6.42M` or `640K`.
  static String compactMmk(num value) {
    final absolute = value.abs();
    if (absolute >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(2)}M';
    }
    if (absolute >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.toStringAsFixed(0);
  }

  static String weekdayShort(DateTime value) => _weekday.format(value);

  static String trendDay(DateTime value) => _trendDay.format(value);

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

  /// Converts ASCII digits to Myanmar digits (`0` → `၀`, … `9` → `၉`).
  ///
  /// MMK amounts deliberately stay in readable Latin digits; only traditional
  /// weight labels are converted.
  static String toMyanmarDigits(String input) {
    return input.replaceAllMapped(
      RegExp('[0-9]'),
      (match) => _myanmarDigits[int.parse(match[0]!)],
    );
  }
}
