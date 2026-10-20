import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/core/utils/app_formatters.dart';
import 'package:shwe_tin/core/utils/myanmar_gold_calculator.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_calculator_input.dart';

/// Interactive Kyat / Pe / Yway + alot kyay + latt kha calculator.
///
/// Lives on the dedicated calculator tab. Both directions use the live Hive
/// rate passed down by the screen, so the receipt updates on every price
/// refresh without any network access.
class GoldCalculatorCard extends StatefulWidget {
  const GoldCalculatorCard({
    super.key,
    required this.sixteenPeYayRate,
    this.fifteenPeYayRate,
    required this.quality,
    required this.standard,
    this.input,
    this.inputRevision = 0,
    this.onReset,
  });

  /// Live MMK-per-tical sell rate for 16 Pe Yay.
  final double sixteenPeYayRate;

  /// Live MMK-per-tical sell rate for 15 Pe Yay; derived when null.
  final double? fifteenPeYayRate;

  final GoldQuality quality;
  final YwayStandard standard;

  /// Optional prefill, e.g. a tapped unit card or a design detail hand-off.
  final GoldCalculatorInput? input;

  /// Increment to re-apply [input] even when the values are unchanged.
  final int inputRevision;

  final VoidCallback? onReset;

  @override
  State<GoldCalculatorCard> createState() => _GoldCalculatorCardState();
}

class _GoldCalculatorCardState extends State<GoldCalculatorCard> {
  static const List<_WeightPreset> _presets = [
    _WeightPreset('1 ရွေး', yway: 1),
    _WeightPreset('2 ရွေး', yway: 2),
    _WeightPreset('4 ရွေး', yway: 4),
    _WeightPreset('1 ပဲ', pe: 1),
    _WeightPreset('2 ပဲ', pe: 2),
    _WeightPreset('4 ပဲ', pe: 4),
    _WeightPreset('8 ပဲ', pe: 8),
    _WeightPreset('1 ကျပ်', kyat: 1),
  ];

  static const List<int> _budgetPresets = [
    100000,
    500000,
    1000000,
    5000000,
    10000000,
  ];

  GoldCalculatorMode _mode = GoldCalculatorMode.weightToMmk;
  bool _includeAlot = false;

  final TextEditingController _kyatCtrl = TextEditingController(text: '0');
  final TextEditingController _peCtrl = TextEditingController(text: '0');
  final TextEditingController _ywayCtrl = TextEditingController(text: '0');
  final TextEditingController _alotKyatCtrl = TextEditingController(text: '0');
  final TextEditingController _alotPeCtrl = TextEditingController(text: '0');
  final TextEditingController _alotYwayCtrl = TextEditingController(text: '0');
  final TextEditingController _lattKhaCtrl = TextEditingController(text: '0');
  final TextEditingController _budgetCtrl = TextEditingController(
    text: '500000',
  );

  @override
  void initState() {
    super.initState();
    _applyInput(widget.input);
  }

  @override
  void didUpdateWidget(covariant GoldCalculatorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.inputRevision != oldWidget.inputRevision) {
      _applyInput(widget.input);
    }
  }

  @override
  void dispose() {
    _kyatCtrl.dispose();
    _peCtrl.dispose();
    _ywayCtrl.dispose();
    _alotKyatCtrl.dispose();
    _alotPeCtrl.dispose();
    _alotYwayCtrl.dispose();
    _lattKhaCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  void _applyInput(GoldCalculatorInput? input) {
    if (input == null) return;

    _mode = input.mode;
    _kyatCtrl.text = AppFormatters.weightNumber(input.kyat);
    _peCtrl.text = AppFormatters.weightNumber(input.pe);
    _ywayCtrl.text = AppFormatters.weightNumber(input.yway);
    _alotKyatCtrl.text = AppFormatters.weightNumber(input.alotKyayKyat);
    _alotPeCtrl.text = AppFormatters.weightNumber(input.alotKyayPe);
    _alotYwayCtrl.text = AppFormatters.weightNumber(input.alotKyayYway);
    _lattKhaCtrl.text = AppFormatters.weightNumber(input.lattKhaMmk);
    _budgetCtrl.text = AppFormatters.weightNumber(input.budgetMmk);
    _includeAlot = input.hasAlotKyay;
  }

  double _parse(TextEditingController controller) =>
      double.tryParse(controller.text.trim()) ?? 0;

  double get _maxYway => widget.standard.ywayPerPe - 0.5;

  void _adjust(
    TextEditingController controller,
    double delta, {
    double? min,
    double? max,
  }) {
    var next = _parse(controller) + delta;
    final floor = min ?? 0;
    if (next < floor) next = floor;
    if (max != null && next > max) next = max;
    controller.text = AppFormatters.weightNumber(next);
    setState(() {});
  }

  void _applyPreset(_WeightPreset preset) {
    _kyatCtrl.text = AppFormatters.weightNumber(preset.kyat);
    _peCtrl.text = AppFormatters.weightNumber(preset.pe);
    _ywayCtrl.text = AppFormatters.weightNumber(preset.yway);
    setState(() => _mode = GoldCalculatorMode.weightToMmk);
  }

  void _reset() {
    _kyatCtrl.text = '0';
    _peCtrl.text = '0';
    _ywayCtrl.text = '0';
    _alotKyatCtrl.text = '0';
    _alotPeCtrl.text = '0';
    _alotYwayCtrl.text = '0';
    _lattKhaCtrl.text = '0';
    _budgetCtrl.text = '500000';
    setState(() {
      _mode = GoldCalculatorMode.weightToMmk;
      _includeAlot = false;
    });
    widget.onReset?.call();
  }

  MyanmarGoldWeight _activeAlotWeight() {
    if (!_includeAlot) return MyanmarGoldWeight(standard: widget.standard);
    return MyanmarGoldWeight(
      kyat: _parse(_alotKyatCtrl),
      pe: _parse(_alotPeCtrl),
      yway: _parse(_alotYwayCtrl),
      standard: widget.standard,
    );
  }

  GoldPriceBreakdown _breakdownFor(MyanmarGoldWeight itemWeight) {
    return MyanmarGoldCalculator.calculateTotalPrice(
      itemWeight: itemWeight,
      alotKyayWeight: _activeAlotWeight(),
      lattKhaMmk: _parse(_lattKhaCtrl),
      sixteenPeYayRate: widget.sixteenPeYayRate,
      fifteenPeYayRate: widget.fifteenPeYayRate,
      goldQuality: widget.quality,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rate = MyanmarGoldCalculator.resolveActiveRate(
      quality: widget.quality,
      sixteenPeYayRate: widget.sixteenPeYayRate,
      fifteenPeYayRate: widget.fifteenPeYayRate,
    );
    final labelStyle = textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: 0.7,
      color: textTheme.bodySmall?.color?.withValues(alpha: 0.7),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: AppPallete.gold.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.calculate_outlined,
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
                        'Live Calculator',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'ရွှေချိန် · ငွေတွက်ချက်',
                        style: textTheme.labelSmall?.copyWith(
                          color: textTheme.bodySmall?.color?.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.restart_alt_rounded, size: 17),
                  label: const Text('Reset'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppPallete.gold,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<GoldCalculatorMode>(
                segments: const [
                  ButtonSegment(
                    value: GoldCalculatorMode.weightToMmk,
                    label: Text('Weight → MMK'),
                  ),
                  ButtonSegment(
                    value: GoldCalculatorMode.mmkToWeight,
                    label: Text('MMK → Weight'),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (selection) {
                  setState(() => _mode = selection.first);
                },
                showSelectedIcon: false,
                style: const ButtonStyle(visualDensity: VisualDensity.compact),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _mode == GoldCalculatorMode.weightToMmk
                  ? 'ရွှေချိန်မှ ငွေတွက်ရန် · Enter weight, see the MMK receipt'
                  : 'ငွေပမာဏမှ ရွှေချိန်တွက်ရန် · Enter a budget, see the weight',
              style: textTheme.labelSmall?.copyWith(
                color: textTheme.bodySmall?.color?.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 18),
            if (_mode == GoldCalculatorMode.weightToMmk)
              ..._buildForward(rate, labelStyle)
            else
              ..._buildReverse(rate, labelStyle),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildForward(double rate, TextStyle? labelStyle) {
    final textTheme = Theme.of(context).textTheme;
    final itemWeight = MyanmarGoldWeight(
      kyat: _parse(_kyatCtrl),
      pe: _parse(_peCtrl),
      yway: _parse(_ywayCtrl),
      standard: widget.standard,
    );
    final breakdown = _breakdownFor(itemWeight);

    return [
      Text('QUICK PRESETS · ရွှေချိန်', style: labelStyle),
      const SizedBox(height: 8),
      Wrap(
        spacing: 7,
        runSpacing: 7,
        children: [
          for (final preset in _presets)
            ActionChip(
              label: Text(preset.label),
              onPressed: () => _applyPreset(preset),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
      const SizedBox(height: 18),
      _WeightGroup(
        title: 'ITEM WEIGHT · ရွှေချိန်',
        labelStyle: labelStyle,
        controls: (kyat: _kyatCtrl, pe: _peCtrl, yway: _ywayCtrl),
        maxYway: _maxYway,
        onAdjust: _adjust,
        onChanged: () => setState(() {}),
      ),
      const SizedBox(height: 14),
      _AlotToggle(
        value: _includeAlot,
        onChanged: (value) => setState(() => _includeAlot = value),
      ),
      if (_includeAlot) ...[
        const SizedBox(height: 14),
        _WeightGroup(
          title: 'ALOT KYAY · အလျော့တွက်',
          labelStyle: labelStyle,
          controls: (kyat: _alotKyatCtrl, pe: _alotPeCtrl, yway: _alotYwayCtrl),
          maxYway: _maxYway,
          onAdjust: _adjust,
          onChanged: () => setState(() {}),
        ),
      ],
      const SizedBox(height: 14),
      _LattKhaField(
        controller: _lattKhaCtrl,
        labelStyle: labelStyle,
        onChanged: () => setState(() {}),
      ),
      const SizedBox(height: 18),
      _ReceiptCard(
        title: 'LIVE RECEIPT · ငွေတွက်ချက်',
        itemWeight: itemWeight,
        breakdown: breakdown,
        footnote: breakdown.usedDerivedFifteenPeYayRate
            ? '15 Pe Yay rate derived from 16 Pe Yay at 15/16.'
            : 'Rounded to whole MMK at '
                  '${AppFormatters.mmk(rate)} per tical.',
      ),
      const SizedBox(height: 6),
      Text(
        'Tip: tap a unit card above to prefill a weight.',
        style: textTheme.labelSmall?.copyWith(
          color: textTheme.bodySmall?.color?.withValues(alpha: 0.45),
        ),
      ),
    ];
  }

  List<Widget> _buildReverse(double rate, TextStyle? labelStyle) {
    final budget = _parse(_budgetCtrl);
    final lattKha = _parse(_lattKhaCtrl);
    final alotWeight = _activeAlotWeight();
    final feesMmk = lattKha + alotWeight.toDecimalKyat() * rate;
    final goldBudget = budget - feesMmk;
    final itemDecimalKyat = goldBudget <= 0 ? 0.0 : goldBudget / rate;
    final itemWeight = MyanmarGoldCalculator.decimalKyatToWeight(
      itemDecimalKyat,
      standard: widget.standard,
    );
    final breakdown = _breakdownFor(itemWeight);
    final shortfall = goldBudget < 0;
    final textTheme = Theme.of(context).textTheme;

    return [
      Text('BUDGET · ငွေပမာဏ', style: labelStyle),
      const SizedBox(height: 8),
      TextField(
        controller: _budgetCtrl,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (_) => setState(() {}),
        style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
        decoration: InputDecoration(
          isDense: true,
          prefixText: 'MMK  ',
          labelText: 'Budget',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 7,
        runSpacing: 7,
        children: [
          for (final amount in _budgetPresets)
            ActionChip(
              label: Text(_compactBudget(amount)),
              onPressed: () {
                _budgetCtrl.text = amount.toString();
                setState(() {});
              },
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
      const SizedBox(height: 16),
      _AlotToggle(
        value: _includeAlot,
        onChanged: (value) => setState(() => _includeAlot = value),
      ),
      if (_includeAlot) ...[
        const SizedBox(height: 14),
        _WeightGroup(
          title: 'ALOT KYAY · အလျော့တွက်',
          labelStyle: labelStyle,
          controls: (kyat: _alotKyatCtrl, pe: _alotPeCtrl, yway: _alotYwayCtrl),
          maxYway: _maxYway,
          onAdjust: _adjust,
          onChanged: () => setState(() {}),
        ),
      ],
      const SizedBox(height: 14),
      _LattKhaField(
        controller: _lattKhaCtrl,
        labelStyle: labelStyle,
        onChanged: () => setState(() {}),
      ),
      const SizedBox(height: 18),
      _EquivalentWeightCard(
        weight: itemWeight,
        rate: rate,
        shortfall: shortfall,
      ),
      const SizedBox(height: 14),
      _ReceiptCard(
        title: 'BUDGET RECEIPT · ငွေတွက်ချက်',
        itemWeight: itemWeight,
        breakdown: breakdown,
        footnote: shortfall
            ? 'The budget is below the alot kyay + latt kha total.'
            : 'Budget minus alot kyay and latt kha, converted at '
                  '${AppFormatters.mmk(rate)} per tical.',
      ),
    ];
  }

  String _compactBudget(int amount) {
    if (amount >= 1000000) return '${amount ~/ 1000000}M';
    return '${amount ~/ 1000}K';
  }
}

class _WeightGroup extends StatelessWidget {
  const _WeightGroup({
    required this.title,
    required this.labelStyle,
    required this.controls,
    required this.maxYway,
    required this.onAdjust,
    required this.onChanged,
  });

  final String title;
  final TextStyle? labelStyle;
  final ({
    TextEditingController kyat,
    TextEditingController pe,
    TextEditingController yway,
  })
  controls;
  final double maxYway;
  final _AdjustCallback onAdjust;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: labelStyle),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final kyat = _StepperField(
              label: 'Kyat',
              burmeseLabel: 'ကျပ်',
              controller: controls.kyat,
              onChanged: onChanged,
              onStep: (delta) => onAdjust(controls.kyat, delta),
            );
            final pe = _StepperField(
              label: 'Pe',
              burmeseLabel: 'ပဲ',
              controller: controls.pe,
              onChanged: onChanged,
              onStep: (delta) => onAdjust(controls.pe, delta, max: 15),
            );
            final yway = _StepperField(
              label: 'Yway',
              burmeseLabel: 'ရွေး',
              controller: controls.yway,
              onChanged: onChanged,
              onStep: (delta) =>
                  onAdjust(controls.yway, delta * 0.5, max: maxYway),
            );

            if (constraints.maxWidth >= 360) {
              return Row(
                children: [
                  Expanded(child: kyat),
                  const SizedBox(width: 8),
                  Expanded(child: pe),
                  const SizedBox(width: 8),
                  Expanded(child: yway),
                ],
              );
            }

            return Column(
              children: [
                kyat,
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: pe),
                    const SizedBox(width: 10),
                    Expanded(child: yway),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _StepperField extends StatelessWidget {
  const _StepperField({
    required this.label,
    required this.burmeseLabel,
    required this.controller,
    required this.onStep,
    required this.onChanged,
  });

  final String label;
  final String burmeseLabel;
  final TextEditingController controller;
  final ValueChanged<double> onStep;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              burmeseLabel,
              style: textTheme.labelSmall?.copyWith(
                color: textTheme.bodySmall?.color?.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.outline),
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
          ),
          child: Row(
            children: [
              _StepButton(icon: Icons.remove_rounded, onTap: () => onStep(-1)),
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: (_) => onChanged(),
                  textAlign: TextAlign.center,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: const InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 11),
                  ),
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _StepButton(icon: Icons.add_rounded, onTap: () => onStep(1)),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: 17),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 38),
      color: AppPallete.gold,
    );
  }
}

class _AlotToggle extends StatelessWidget {
  const _AlotToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add alot kyay',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'အလျော့တွက် wastage added to the gold value',
                  style: textTheme.labelSmall?.copyWith(
                    color: textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _LattKhaField extends StatelessWidget {
  const _LattKhaField({
    required this.controller,
    required this.labelStyle,
    required this.onChanged,
  });

  final TextEditingController controller;
  final TextStyle? labelStyle;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('LATT KHA · လက်ခ (SMITHING FEE)', style: labelStyle),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => onChanged(),
          decoration: InputDecoration(
            isDense: true,
            prefixText: 'MMK  ',
            hintText: '0',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ],
    );
  }
}

class _EquivalentWeightCard extends StatelessWidget {
  const _EquivalentWeightCard({
    required this.weight,
    required this.rate,
    required this.shortfall,
  });

  final MyanmarGoldWeight weight;
  final double rate;
  final bool shortfall;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppPallete.gold.withValues(alpha: 0.35)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppPallete.gold.withValues(alpha: isDark ? 0.20 : 0.14),
            Theme.of(context).colorScheme.surfaceContainerHighest,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.scale_outlined,
                size: 15,
                color: AppPallete.gold,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'EQUIVALENT GOLD · ရရှိမည့်ရွှေချိန်',
                  style: textTheme.labelSmall?.copyWith(
                    color: AppPallete.gold,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              weight.toBurmeseString(),
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${weight.toEnglishString()} · '
            '${weight.toGrams().toStringAsFixed(2)} g',
            style: textTheme.labelSmall?.copyWith(
              color: textTheme.bodySmall?.color?.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'at ${AppFormatters.mmk(rate)} per tical',
            style: textTheme.labelSmall?.copyWith(
              color: textTheme.bodySmall?.color?.withValues(alpha: 0.6),
            ),
          ),
          if (shortfall) ...[
            const SizedBox(height: 8),
            Text(
              'The budget is below the alot kyay + latt kha total.',
              style: textTheme.labelSmall?.copyWith(
                color: AppPallete.negative,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({
    required this.title,
    required this.itemWeight,
    required this.breakdown,
    required this.footnote,
  });

  final String title;
  final MyanmarGoldWeight itemWeight;
  final GoldPriceBreakdown breakdown;
  final String footnote;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final alotWeight = breakdown.alotKyayWeight;
    final hasAlot = alotWeight.toDecimalKyat() > 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppPallete.gold.withValues(alpha: 0.4)),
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
          Text(
            title,
            style: textTheme.labelSmall?.copyWith(
              color: AppPallete.gold,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            itemWeight.toBurmeseString(),
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            '${itemWeight.toEnglishString()} · '
            '${itemWeight.toGrams().toStringAsFixed(2)} g',
            style: textTheme.labelSmall?.copyWith(
              color: textTheme.bodySmall?.color?.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 14),
          _ReceiptRow(
            label: 'Base Gold Cost',
            detail: 'ရွှေတန်ဖိုး',
            value: AppFormatters.mmk(breakdown.goldValueMmk),
          ),
          const SizedBox(height: 10),
          _ReceiptRow(
            label: 'Alot Kyay Cost',
            detail: hasAlot
                ? '${alotWeight.toBurmeseString()} (wastage)'
                : 'Not included',
            value: AppFormatters.mmk(breakdown.alotKyayValueMmk),
          ),
          const SizedBox(height: 10),
          _ReceiptRow(
            label: 'Latt Kha Fee',
            detail: 'Flat craftsmanship fee',
            value: AppFormatters.mmk(breakdown.lattKhaMmk),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  'GRAND TOTAL',
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    AppFormatters.mmk(breakdown.totalMmk),
                    style: textTheme.titleLarge?.copyWith(
                      color: AppPallete.gold,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            footnote,
            style: textTheme.labelSmall?.copyWith(
              color: textTheme.bodySmall?.color?.withValues(alpha: 0.62),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.detail,
    required this.value,
  });

  final String label;
  final String detail;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: textTheme.bodySmall?.color?.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

class _WeightPreset {
  const _WeightPreset(this.label, {this.kyat = 0, this.pe = 0, this.yway = 0});

  final String label;
  final double kyat;
  final double pe;
  final double yway;
}

typedef _AdjustCallback =
    void Function(
      TextEditingController controller,
      double delta, {
      double? min,
      double? max,
    });
