import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/common/widgets/app_refresh_indicator.dart';
import 'package:shwe_tin/core/common/widgets/empty_state.dart';
import 'package:shwe_tin/core/common/widgets/loader.dart';
import 'package:shwe_tin/core/common/widgets/section_header.dart';
import 'package:shwe_tin/core/localization/app_strings.dart';
import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/core/utils/app_formatters.dart';
import 'package:shwe_tin/core/utils/myanmar_gold_calculator.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_calculator_input.dart';
import 'package:shwe_tin/features/prices/presentation/cubit/gold_price_cubit.dart';
import 'package:shwe_tin/features/prices/presentation/cubit/gold_price_state.dart';
import 'package:shwe_tin/features/prices/presentation/widgets/gold_calculator_card.dart';
import 'package:shwe_tin/features/prices/presentation/widgets/quick_unit_rate_grid.dart';

/// Dedicated calculator tab: live rate bar, unit reference grid, and the
/// interactive Kyat / Pe / Yway receipt calculator.
class GoldCalculatorScreen extends StatefulWidget {
  const GoldCalculatorScreen({
    super.key,
    this.prefill,
    this.prefillRevision = 0,
  });

  /// Prefill handed over by the design detail "Open in Calculator" action.
  final GoldCalculatorInput? prefill;

  /// Changes whenever [prefill] should be re-applied.
  final int prefillRevision;

  @override
  State<GoldCalculatorScreen> createState() => _GoldCalculatorScreenState();
}

class _GoldCalculatorScreenState extends State<GoldCalculatorScreen> {
  final GlobalKey _calculatorKey = GlobalKey();

  GoldQuality _quality = GoldQuality.sixteenPeYay;
  YwayStandard _standard = YwayStandard.yangon128;
  GoldCalculatorInput? _input;
  int _revision = 0;
  int? _selectedUnit;

  @override
  void initState() {
    super.initState();
    final prefill = widget.prefill;
    if (prefill != null) {
      _quality = prefill.quality;
      _input = prefill;
      _revision = widget.prefillRevision;
    }
  }

  @override
  void didUpdateWidget(covariant GoldCalculatorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final prefill = widget.prefill;
    if (prefill != null &&
        widget.prefillRevision != oldWidget.prefillRevision) {
      _quality = prefill.quality;
      _input = prefill;
      _revision++;
      _selectedUnit = null;
      _scrollToCalculator();
    }
  }

  void _applyInput(GoldCalculatorInput input, {int? selectedUnit}) {
    setState(() {
      _quality = input.quality;
      _input = input;
      _revision++;
      _selectedUnit = selectedUnit;
    });
    _scrollToCalculator();
  }

  void _scrollToCalculator() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _calculatorKey.currentContext;
      if (!mounted || target == null) return;
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
        alignment: 0.02,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GoldPriceCubit, GoldPriceState>(
      builder: (context, state) {
        if (state.status == GoldPriceStatus.loading && state.prices.isEmpty) {
          return const Loader();
        }

        final sixteenPeYayRate = state.sixteenPeYayPrice?.sellPrice;
        final tr = context.tr;
        if (sixteenPeYayRate == null || sixteenPeYayRate <= 0) {
          return EmptyState(
            icon: Icons.calculate_outlined,
            title: tr.liveRateUnavailable,
            message: tr.liveRateMissingMessage,
            action: FilledButton.icon(
              onPressed: () => context.read<GoldPriceCubit>().refreshPrices(),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(tr.refreshPrices),
            ),
          );
        }

        final fifteenPeYayRate = state.fifteenPeYayPrice?.sellPrice;
        final rate = MyanmarGoldCalculator.resolveActiveRate(
          quality: _quality,
          sixteenPeYayRate: sixteenPeYayRate,
          fifteenPeYayRate: fifteenPeYayRate,
        );
        final derived =
            _quality == GoldQuality.fifteenPeYay &&
            (fifteenPeYayRate == null || fifteenPeYayRate <= 0);
        final units = MyanmarGoldCalculator.getUnitRates(
          oneKyatRate: rate,
          standard: _standard,
        );
        final textTheme = Theme.of(context).textTheme;

        return AppRefreshIndicator(
          onRefresh: () => _refreshCalculatorRates(context),
          child: ListView(
            physics: kFeedScrollPhysics,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              _RateBar(
                quality: _quality,
                standard: _standard,
                rate: rate,
                derived: derived,
                onQualityChanged: (quality) =>
                    setState(() => _quality = quality),
                onStandardChanged: (standard) =>
                    setState(() => _standard = standard),
              ),
              const SizedBox(height: 22),
              SectionHeader(
                title: tr.quickUnitReference,
                subtitle: tr.liveMmkPerUnit,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppPallete.gold.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    _standard == YwayStandard.yangon128 ? '128' : '120',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppPallete.gold,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              QuickUnitRateGrid(
                units: units,
                selectedIndex: _selectedUnit,
                onSelect: (index, weight) {
                  _applyInput(
                    GoldCalculatorInput(
                      kyat: weight.kyat,
                      pe: weight.pe,
                      yway: weight.yway,
                      quality: _quality,
                      mode: GoldCalculatorMode.weightToMmk,
                    ),
                    selectedUnit: index,
                  );
                },
              ),
              const SizedBox(height: 26),
              KeyedSubtree(
                key: _calculatorKey,
                child: GoldCalculatorCard(
                  sixteenPeYayRate: sixteenPeYayRate,
                  fifteenPeYayRate: fifteenPeYayRate,
                  quality: _quality,
                  standard: _standard,
                  input: _input,
                  inputRevision: _revision,
                  onReset: () => setState(() => _selectedUnit = null),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                tr.calculatorFooter,
                textAlign: TextAlign.center,
                style: textTheme.labelSmall?.copyWith(
                  color: textTheme.bodySmall?.color?.withValues(alpha: 0.45),
                  height: 1.5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RateBar extends StatelessWidget {
  const _RateBar({
    required this.quality,
    required this.standard,
    required this.rate,
    required this.derived,
    required this.onQualityChanged,
    required this.onStandardChanged,
  });

  final GoldQuality quality;
  final YwayStandard standard;
  final double rate;
  final bool derived;
  final ValueChanged<GoldQuality> onQualityChanged;
  final ValueChanged<YwayStandard> onStandardChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tr = context.tr;
    final qualityLabel = tr.qualityLabel(quality.label);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppPallete.gold.withValues(alpha: 0.3)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppPallete.gold.withValues(alpha: isDark ? 0.22 : 0.16),
            Theme.of(context).colorScheme.surfaceContainerHighest,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: AppPallete.gold.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.savings_rounded,
                  color: AppPallete.gold,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr.liveRateHeading(qualityLabel),
                      style: textTheme.labelSmall?.copyWith(
                        color: AppPallete.gold,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.9,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        AppFormatters.mmk(rate),
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ),
                    Text(
                      tr.perTicalQuality(qualityLabel),
                      style: textTheme.labelSmall?.copyWith(
                        color: textTheme.bodySmall?.color?.withValues(
                          alpha: 0.65,
                        ),
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              if (derived)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppPallete.gold.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '15/16',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppPallete.gold,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final option in GoldQuality.values)
                _ToggleChip(
                  label: tr.qualityLabel(option.label),
                  selected: quality == option,
                  onTap: () => onQualityChanged(option),
                ),
            ],
          ),
          const SizedBox(height: 7),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final option in YwayStandard.values)
                _ToggleChip(
                  label: option == YwayStandard.yangon128
                      ? tr.ywayYangon
                      : tr.ywayUpper,
                  selected: standard == option,
                  onTap: () => onStandardChanged(option),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      selectedColor: AppPallete.gold.withValues(alpha: 0.18),
      side: BorderSide(
        color: selected
            ? AppPallete.gold.withValues(alpha: 0.6)
            : Theme.of(context).colorScheme.outline,
      ),
      labelStyle: textTheme.labelSmall?.copyWith(
        fontSize: 11,
        height: 1.45,
        fontWeight: FontWeight.w700,
        color: selected ? AppPallete.gold : null,
      ),
    );
  }
}

/// Pull-to-refresh on the calculator keeps the live rate banner and the unit
/// reference cards in step with the market tab.
Future<void> _refreshCalculatorRates(BuildContext context) async {
  final cubit = context.read<GoldPriceCubit>();
  await Future<void>.delayed(const Duration(milliseconds: 800));
  await cubit.refreshPrices();
}
