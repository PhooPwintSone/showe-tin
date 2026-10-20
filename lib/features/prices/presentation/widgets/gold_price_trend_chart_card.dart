import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:shwe_tin/core/common/widgets/change_badge.dart';
import 'package:shwe_tin/core/localization/app_strings.dart';
import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/core/utils/app_formatters.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_price_history_entry.dart';

/// The three series the trend chart can display.
enum GoldPriceTrendSeries {
  sixteenPeYay('16 Pe Yay (MMK)', 'MMK'),
  fifteenPeYay('15 Pe Yay (MMK)', 'MMK'),
  global('Global (USD/oz)', 'USD');

  const GoldPriceTrendSeries(this.label, this.currency);

  final String label;
  final String currency;

  String labelFor(AppStrings tr) => switch (this) {
    GoldPriceTrendSeries.sixteenPeYay => tr.seriesSixteen,
    GoldPriceTrendSeries.fifteenPeYay => tr.seriesFifteen,
    GoldPriceTrendSeries.global => tr.seriesGlobal,
  };

  double valueOf(GoldPriceHistoryEntry entry) => switch (this) {
    GoldPriceTrendSeries.sixteenPeYay => entry.myanmar16PeYayMmk,
    GoldPriceTrendSeries.fifteenPeYay => entry.myanmar15PeYayMmk,
    GoldPriceTrendSeries.global => entry.globalUsdPerOunce,
  };
}

/// Luxury-gold themed 7-day line chart with a series toggle and touch tooltips.
///
/// [entries] must be sorted oldest first; [GoldPriceState.sortedHistory] already
/// guarantees that.
class GoldPriceTrendChartCard extends StatefulWidget {
  const GoldPriceTrendChartCard({super.key, required this.entries});

  final List<GoldPriceHistoryEntry> entries;

  @override
  State<GoldPriceTrendChartCard> createState() =>
      _GoldPriceTrendChartCardState();
}

class _GoldPriceTrendChartCardState extends State<GoldPriceTrendChartCard> {
  GoldPriceTrendSeries _series = GoldPriceTrendSeries.sixteenPeYay;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall?.color?.withValues(alpha: 0.6);
    final tr = context.tr;
    final entries = widget.entries;
    final values = entries.map(_series.valueOf).toList(growable: false);

    final first = values.isEmpty ? 0.0 : values.first;
    final last = values.isEmpty ? 0.0 : values.last;
    final change = last - first;
    final percent = first == 0 ? null : (change / first) * 100;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr.sevenDayGoldTrend,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        entries.isEmpty
                            ? tr.waitingForHistory
                            : tr.dailyCloseSessions(entries.length),
                        style: textTheme.labelSmall?.copyWith(color: muted),
                      ),
                    ],
                  ),
                ),
                if (entries.length >= 2)
                  ChangeBadge(
                    change: change,
                    percent: percent,
                    currency: _series.currency,
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final series in GoldPriceTrendSeries.values)
                  ChoiceChip(
                    label: Text(series.labelFor(tr)),
                    selected: _series == series,
                    onSelected: (_) => setState(() => _series = series),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            if (entries.length < 2)
              const _EmptyTrend()
            else
              SizedBox(
                height: 190,
                child: LineChart(_buildChartData(context, entries, values)),
              ),
          ],
        ),
      ),
    );
  }

  LineChartData _buildChartData(
    BuildContext context,
    List<GoldPriceHistoryEntry> entries,
    List<double> values,
  ) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final muted = textTheme.bodySmall?.color?.withValues(alpha: 0.6);
    final outline = theme.colorScheme.outline;

    final rawMin = values.reduce(math.min);
    final rawMax = values.reduce(math.max);
    final span = rawMax - rawMin;
    final padding = span == 0
        ? (rawMax.abs() * 0.02).clamp(1.0, double.infinity)
        : span * 0.22;
    final minY = rawMin - padding;
    final maxY = rawMax + padding;
    final interval = (maxY - minY) / 3;

    final areaGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        AppPallete.gold.withValues(alpha: isDark ? 0.42 : 0.32),
        AppPallete.gold.withValues(alpha: 0.0),
      ],
    );

    return LineChartData(
      minX: 0,
      maxX: (values.length - 1).toDouble(),
      minY: minY,
      maxY: maxY,
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: interval,
        getDrawingHorizontalLine: (value) => FlLine(
          color: outline.withValues(alpha: isDark ? 0.5 : 0.7),
          strokeWidth: 1,
        ),
      ),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(),
        rightTitles: const AxisTitles(),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 54,
            interval: interval,
            getTitlesWidget: (value, meta) => SideTitleWidget(
              meta: meta,
              space: 6,
              child: Text(
                _series.currency == 'USD'
                    ? AppFormatters.usd(value)
                    : AppFormatters.compactMmk(value),
                style: textTheme.labelSmall?.copyWith(color: muted),
              ),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            interval: 1,
            getTitlesWidget: (value, meta) {
              final index = value.round();
              if (index < 0 || index >= entries.length) {
                return const SizedBox.shrink();
              }
              return SideTitleWidget(
                meta: meta,
                space: 8,
                child: Text(
                  AppFormatters.weekdayShort(entries[index].date),
                  style: textTheme.labelSmall?.copyWith(color: muted),
                ),
              );
            },
          ),
        ),
      ),
      lineTouchData: LineTouchData(
        enabled: true,
        touchSpotThreshold: 28,
        getTouchedSpotIndicator: (barData, spotIndexes) => [
          for (final _ in spotIndexes)
            TouchedSpotIndicatorData(
              FlLine(
                color: AppPallete.gold.withValues(alpha: 0.55),
                strokeWidth: 1,
                dashArray: const [4, 4],
              ),
              FlDotData(
                show: true,
                getDotPainter: (spot, percent, bar, index) =>
                    FlDotCirclePainter(
                      radius: 4.5,
                      color: AppPallete.gold,
                      strokeColor: theme.colorScheme.surface,
                      strokeWidth: 2,
                    ),
              ),
            ),
        ],
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (spot) => AppPallete.onyx,
          tooltipBorderRadius: BorderRadius.circular(12),
          tooltipPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          getTooltipItems: (touchedSpots) => [
            for (final spot in touchedSpots) _tooltipItem(entries, spot),
          ],
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: [
            for (var i = 0; i < values.length; i++)
              FlSpot(i.toDouble(), values[i]),
          ],
          isCurved: true,
          curveSmoothness: 0.28,
          preventCurveOverShooting: true,
          color: AppPallete.gold,
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(show: true, gradient: areaGradient),
        ),
      ],
    );
  }

  LineTooltipItem _tooltipItem(
    List<GoldPriceHistoryEntry> entries,
    LineBarSpot spot,
  ) {
    final index = spot.x.round();
    final safeIndex = index < 0
        ? 0
        : (index >= entries.length ? entries.length - 1 : index);
    final entry = entries[safeIndex];
    final value = _series.valueOf(entry);
    final price = _series.currency == 'USD'
        ? AppFormatters.usd(value)
        : AppFormatters.mmk(value);

    return LineTooltipItem(
      '${AppFormatters.trendDay(entry.date)}\n$price',
      const TextStyle(
        color: AppPallete.gold,
        fontWeight: FontWeight.w800,
        fontSize: 12,
        height: 1.4,
      ),
    );
  }
}

class _EmptyTrend extends StatelessWidget {
  const _EmptyTrend();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tr = context.tr;

    return SizedBox(
      height: 190,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.show_chart_rounded,
            size: 32,
            color: AppPallete.gold.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 10),
          Text(
            tr.notEnoughHistory,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            tr.refreshForTrend,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: textTheme.bodySmall?.color?.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
