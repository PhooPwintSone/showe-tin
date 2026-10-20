import 'package:flutter/material.dart';

import 'package:shwe_tin/core/common/widgets/change_badge.dart';
import 'package:shwe_tin/core/localization/app_strings.dart';
import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/core/utils/app_formatters.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_price.dart';

class PriceCard extends StatelessWidget {
  const PriceCard({super.key, required this.price, this.highlighted = false});

  final GoldPrice price;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tr = context.tr;
    final title = price.isGlobal ? tr.globalGoldPrice : tr.myanmarGoldPrice;
    final icon = price.isGlobal
        ? Icons.public_rounded
        : Icons.account_balance_rounded;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: highlighted
              ? AppPallete.gold
              : Theme.of(context).colorScheme.outline,
          width: highlighted ? 1.4 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color: AppPallete.gold.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: AppPallete.gold, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${tr.goldGrade(price.goldGrade)} · '
                        '${tr.unitLabel(price.unit)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: textTheme.bodySmall?.color?.withValues(
                            alpha: 0.58,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ChangeBadge(
                  change: price.sellChange,
                  percent: price.sellChangePercent,
                  currency: price.currency,
                  compact: true,
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _RateColumn(
                    label: tr.buy,
                    value: price.buyPrice,
                    currency: price.currency,
                    change: price.buyChange,
                    changePercent: price.buyChangePercent,
                  ),
                ),
                Container(
                  width: 1,
                  height: 58,
                  color: Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _RateColumn(
                    label: tr.sell,
                    value: price.sellPrice,
                    currency: price.currency,
                    change: price.sellChange,
                    changePercent: price.sellChangePercent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 14,
                  color: textTheme.bodySmall?.color?.withValues(alpha: 0.5),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${tr.lastUpdated} · '
                    '${AppFormatters.timestamp(price.updatedAt)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: textTheme.bodySmall?.color?.withValues(
                        alpha: 0.55,
                      ),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RateColumn extends StatelessWidget {
  const _RateColumn({
    required this.label,
    required this.value,
    required this.currency,
    required this.change,
    required this.changePercent,
  });

  final String label;
  final double value;
  final String currency;
  final double? change;
  final double? changePercent;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: textTheme.labelSmall?.copyWith(
            color: textTheme.bodySmall?.color?.withValues(alpha: 0.55),
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            AppFormatters.price(value, currency),
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(height: 6),
        ChangeBadge(change: change, percent: changePercent, currency: currency),
      ],
    );
  }
}
