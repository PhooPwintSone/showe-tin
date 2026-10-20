import 'package:flutter/material.dart';

import 'package:shwe_tin/core/localization/app_strings.dart';
import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/core/utils/app_formatters.dart';
import 'package:shwe_tin/core/utils/myanmar_gold_calculator.dart';

/// Live per-unit MMK prices (1 kyat / 1 pe / 1 yway / 0.5 yway) as a 2x2
/// reference grid. Tapping a card hands the matching weight to the calculator.
class QuickUnitRateGrid extends StatelessWidget {
  const QuickUnitRateGrid({
    super.key,
    required this.units,
    required this.onSelect,
    this.selectedIndex,
  });

  final UnitRateSummary units;

  /// Called with the tapped card index and its traditional weight.
  final void Function(int index, MyanmarGoldWeight weight) onSelect;

  /// Highlights the card currently feeding the calculator, if any.
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final specs = [
      _UnitSpec(
        title: tr.oneKyat,
        burmese: tr.isMyanmar ? '1 Kyat' : '၁ ကျပ်သား',
        icon: Icons.workspace_premium_rounded,
        value: units.oneKyatMmk,
        weight: MyanmarGoldWeight(kyat: 1, standard: units.standard),
      ),
      _UnitSpec(
        title: tr.onePe,
        burmese: tr.isMyanmar ? '1 Pe' : '၁ ပဲဖိုး',
        icon: Icons.circle_outlined,
        value: units.onePeMmk,
        weight: MyanmarGoldWeight(pe: 1, standard: units.standard),
      ),
      _UnitSpec(
        title: tr.oneYway,
        burmese: tr.isMyanmar ? '1 Yway' : '၁ ရွေးဖိုး',
        icon: Icons.radio_button_unchecked,
        value: units.oneYwayMmk,
        weight: MyanmarGoldWeight(yway: 1, standard: units.standard),
      ),
      _UnitSpec(
        title: tr.halfYway,
        burmese: tr.isMyanmar ? '0.5 Yway' : 'တစ်ခြမ်း (၀.၅ ရွေး)',
        icon: Icons.remove_circle_outline,
        value: units.halfYwayMmk,
        weight: MyanmarGoldWeight(yway: 0.5, standard: units.standard),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: specs.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 104,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (context, index) {
        return _UnitTile(
          spec: specs[index],
          selected: selectedIndex == index,
          onTap: () => onSelect(index, specs[index].weight),
        );
      },
    );
  }
}

class _UnitTile extends StatelessWidget {
  const _UnitTile({
    required this.spec,
    required this.selected,
    required this.onTap,
  });

  final _UnitSpec spec;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: selected
          ? AppPallete.gold.withValues(alpha: 0.14)
          : scheme.surfaceContainerHighest.withValues(alpha: 0.4),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? AppPallete.gold
                  : scheme.outline.withValues(alpha: 0.75),
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(spec.icon, size: 15, color: AppPallete.gold),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      spec.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.45,
                      ),
                    ),
                  ),
                  if (selected)
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 14,
                      color: AppPallete.gold,
                    ),
                ],
              ),
              Text(
                spec.burmese,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                  height: 1.45,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  AppFormatters.mmk(spec.value),
                  maxLines: 1,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: selected ? AppPallete.gold : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnitSpec {
  const _UnitSpec({
    required this.title,
    required this.burmese,
    required this.icon,
    required this.value,
    required this.weight,
  });

  final String title;
  final String burmese;
  final IconData icon;
  final double value;
  final MyanmarGoldWeight weight;
}
