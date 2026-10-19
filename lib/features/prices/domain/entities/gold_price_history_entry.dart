/// A single day's closing snapshot of the tracked gold markets.
///
/// One entry exists per calendar day; [id] is derived from the date so that
/// refreshing the live prices upserts today's row instead of duplicating it.
class GoldPriceHistoryEntry {
  const GoldPriceHistoryEntry({
    required this.id,
    required this.date,
    required this.globalUsdPerOunce,
    required this.myanmar16PeYayMmk,
    required this.myanmar15PeYayMmk,
  });

  final String id;
  final DateTime date;
  final double globalUsdPerOunce;
  final double myanmar16PeYayMmk;
  final double myanmar15PeYayMmk;

  /// Normalises [date] to midnight so one entry exists per calendar day.
  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Stable id keyed by calendar day, used for upserts.
  static String idForDate(DateTime date) {
    final day = dateOnly(date);
    final month = day.month.toString().padLeft(2, '0');
    final dayOfMonth = day.day.toString().padLeft(2, '0');
    return 'history_${day.year}$month$dayOfMonth';
  }
}
