import 'package:flutter/material.dart';

import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/core/utils/app_formatters.dart';
import 'package:shwe_tin/core/utils/myanmar_gold_calculator.dart';
import 'package:shwe_tin/features/prices/presentation/widgets/gold_unit_converter_sheet.dart';

/// Live per-unit MMK prices (1 kyat / 1 pe / 1 yway / 0.5 yway) with a
/// 16 / 15 Pe Yay toggle and a shortcut into the full converter sheet.
class QuickUnitRateGrid extends StatefulWidget {
  const QuickUnitRateGrid({
    super.key,
    required this.sixteenPeYayRate,
    this.fifteenPeYayRate,
    this.standard = YwayStandard.yangon128,
  });

  /// Live MMK-per-tical sell rate for 16 Pe Yay.
  final double sixteenPeYayRate;

  /// Live MMK-per-tical sell rate for 15 Pe Yay; derived when null.
  final double? fifteenPeYayRate;

  final YwayStandard standard;

  @override
  State<QuickUnitRateGrid> createState() => _QuickUnitRateGridState();
}

class _QuickUnitRateGridState extends State<QuickUnitRateGrid> {
  GoldQuality _quality = GoldQuality.sixteenPeYay;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rate = MyanmarGoldCalculator.resolveActiveRate(
      quality: _quality,
      sixteenPeYayRate: widget.sixteenPeYayRate,
      fifteenPeYayRate: widget.fifteenPeYayRate,
    );
    final derived =
        _quality == GoldQuality.fifteenPeYay &&
        (widget.fifteenPeYayRate == null || widget.fifteenPeYayRate! <= 0);
    final units = MyanmarGoldCalculator.getUnitRates(
      oneKyatRate: rate,
      standard: widget.standard,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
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
                        'Unit Rates',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Live MMK for each weight unit',
                        style: textTheme.labelSmall?.copyWith(
                          color: textTheme.bodySmall?.color?.withValues(
                            alpha: 0.65,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (derived)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppPallete.gold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '15/16',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppPallete.gold,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final quality in GoldQuality.values)
                  ChoiceChip(
                    label: Text('${quality.label} · ${quality.burmeseLabel}'),
                    selected: _quality == quality,
                    onSelected: (_) => setState(() => _quality = quality),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _UnitTile(
                      title: '1 Kyat',
                      burmese: '၁ ကျပ်သား',
                      icon: Icons.workspace_premium_rounded,
                      value: AppFormatters.mmk(units.oneKyatMmk),
                      emphasis: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _UnitTile(
                      title: '1 Pe',
                      burmese: '၁ ပဲဖိုး',
                      icon: Icons.circle_outlined,
                      value: AppFormatters.mmk(units.onePeMmk),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _UnitTile(
                      title: '1 Yway',
                      burmese: '၁ ရွေးဖိုး',
                      icon: Icons.radio_button_unchecked,
                      value: AppFormatters.mmk(units.oneYwayMmk),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _UnitTile(
                      title: '0.5 Yway',
                      burmese: 'တစ်ခြမ်း',
                      icon: Icons.remove_circle_outline,
                      value: AppFormatters.mmk(units.halfYwayMmk),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: () => showGoldUnitConverterSheet(
                  context,
                  sixteenPeYayRate: widget.sixteenPeYayRate,
                  fifteenPeYayRate: widget.fifteenPeYayRate,
                  standard: widget.standard,
                  initialQuality: _quality,
                ),
                icon: const Icon(Icons.calculate_rounded, size: 18),
                label: const Text('Open gold calculator'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitTile extends StatelessWidget {
  const _UnitTile({
    required this.title,
    required this.burmese,
    required this.value,
    required this.icon,
    this.emphasis = false,
  });

  final String title;
  final String burmese;
  final String value;
  final IconData icon;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: emphasis
              ? AppPallete.gold.withValues(alpha: 0.55)
              : scheme.outline.withValues(alpha: 0.7),
        ),
        color: emphasis
            ? AppPallete.gold.withValues(alpha: 0.12)
            : scheme.surfaceContainerHighest.withValues(alpha: 0.45),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: AppPallete.gold),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  title,
                  style: textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            burmese,
            style: textTheme.labelSmall?.copyWith(
              color: textTheme.bodySmall?.color?.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w900,
                color: emphasis ? AppPallete.gold : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
