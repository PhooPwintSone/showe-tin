import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/core/utils/app_formatters.dart';
import 'package:shwe_tin/core/utils/myanmar_gold_calculator.dart';

/// Opens [GoldUnitConverterSheet] as a scrollable, keyboard-aware modal sheet.
Future<void> showGoldUnitConverterSheet(
  BuildContext context, {
  required double sixteenPeYayRate,
  double? fifteenPeYayRate,
  YwayStandard standard = YwayStandard.yangon128,
  GoldQuality initialQuality = GoldQuality.sixteenPeYay,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => GoldUnitConverterSheet(
      sixteenPeYayRate: sixteenPeYayRate,
      fifteenPeYayRate: fifteenPeYayRate,
      standard: standard,
      initialQuality: initialQuality,
    ),
  );
}

/// Interactive Kyat / Pe / Yway calculator with a "MMK to weight" reverse mode.
class GoldUnitConverterSheet extends StatefulWidget {
  const GoldUnitConverterSheet({
    super.key,
    required this.sixteenPeYayRate,
    this.fifteenPeYayRate,
    this.standard = YwayStandard.yangon128,
    this.initialQuality = GoldQuality.sixteenPeYay,
  });

  /// Live MMK-per-tical sell rate for 16 Pe Yay.
  final double sixteenPeYayRate;

  /// Live MMK-per-tical sell rate for 15 Pe Yay; derived when null.
  final double? fifteenPeYayRate;

  final YwayStandard standard;
  final GoldQuality initialQuality;

  @override
  State<GoldUnitConverterSheet> createState() => _GoldUnitConverterSheetState();
}

class _GoldUnitConverterSheetState extends State<GoldUnitConverterSheet> {
  static const List<_Preset> _presets = [
    _Preset('1 ရွေး', yway: 1),
    _Preset('2 ရွေး', yway: 2),
    _Preset('4 ရွေး (0.5 ပဲ)', yway: 4),
    _Preset('1 ပဲ', pe: 1),
    _Preset('2 ပဲ', pe: 2),
    _Preset('4 ပဲ (0.25 ကျပ်)', pe: 4),
    _Preset('8 ပဲ (0.5 ကျပ်)', pe: 8),
    _Preset('1 ကျပ်', kyat: 1),
  ];

  static const List<int> _budgetPresets = [
    100000,
    500000,
    1000000,
    5000000,
    10000000,
  ];

  late GoldQuality _quality = widget.initialQuality;
  bool _reverse = false;
  bool _includeAlot = false;

  final TextEditingController _kyatCtrl = TextEditingController(text: '0');
  final TextEditingController _peCtrl = TextEditingController(text: '0');
  final TextEditingController _ywayCtrl = TextEditingController(text: '0');
  final TextEditingController _alotKyatCtrl = TextEditingController(text: '0');
  final TextEditingController _alotPeCtrl = TextEditingController(text: '0');
  final TextEditingController _alotYwayCtrl = TextEditingController(text: '0');
  final TextEditingController _budgetCtrl = TextEditingController(
    text: '500000',
  );

  @override
  void dispose() {
    _kyatCtrl.dispose();
    _peCtrl.dispose();
    _ywayCtrl.dispose();
    _alotKyatCtrl.dispose();
    _alotPeCtrl.dispose();
    _alotYwayCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  double _parse(TextEditingController controller) =>
      double.tryParse(controller.text.trim()) ?? 0;

  void _adjust(
    TextEditingController controller,
    double delta, {
    double min = 0,
    double? max,
  }) {
    var next = _parse(controller) + delta;
    if (next < min) next = min;
    if (max != null && next > max) next = max;
    controller.text = AppFormatters.weightNumber(next);
    setState(() {});
  }

  void _applyPreset(_Preset preset) {
    _kyatCtrl.text = AppFormatters.weightNumber(preset.kyat);
    _peCtrl.text = AppFormatters.weightNumber(preset.pe);
    _ywayCtrl.text = AppFormatters.weightNumber(preset.yway);
    setState(() => _reverse = false);
  }

  double get _maxYway => widget.standard.ywayPerPe - 0.5;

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

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Gold Unit Calculator',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Convert Kyat / Pe / Yway into MMK, or work backwards from '
                'a budget using live rates.',
                style: textTheme.bodySmall?.copyWith(
                  color: textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              _RateBanner(quality: _quality, rate: rate, derived: derived),
              const SizedBox(height: 16),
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
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Weight → MMK'),
                    selected: !_reverse,
                    onSelected: (_) => setState(() => _reverse = false),
                  ),
                  ChoiceChip(
                    label: const Text('MMK → Weight'),
                    selected: _reverse,
                    onSelected: (_) => setState(() => _reverse = true),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (_reverse) ..._buildReverse(rate) else ..._buildForward(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildForward() {
    final textTheme = Theme.of(context).textTheme;
    final labelStyle = textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: 0.6,
      color: textTheme.bodySmall?.color?.withValues(alpha: 0.7),
    );

    return [
      Text('QUICK PRESETS', style: labelStyle),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final preset in _presets)
            ActionChip(
              label: Text(preset.label),
              onPressed: () => _applyPreset(preset),
            ),
        ],
      ),
      const SizedBox(height: 20),
      _weightInputs(
        title: 'GOLD WEIGHT',
        labelStyle: labelStyle,
        kyatCtrl: _kyatCtrl,
        peCtrl: _peCtrl,
        ywayCtrl: _ywayCtrl,
      ),
      const SizedBox(height: 14),
      _AlotToggle(
        value: _includeAlot,
        onChanged: (value) => setState(() => _includeAlot = value),
      ),
      if (_includeAlot) ...[
        const SizedBox(height: 14),
        _weightInputs(
          title: 'ALOT KYAY · အလျော့တွက်',
          labelStyle: labelStyle,
          kyatCtrl: _alotKyatCtrl,
          peCtrl: _alotPeCtrl,
          ywayCtrl: _alotYwayCtrl,
        ),
      ],
      const SizedBox(height: 20),
      _forwardResult(),
    ];
  }

  List<Widget> _buildReverse(double rate) {
    final textTheme = Theme.of(context).textTheme;

    return [
      TextField(
        controller: _budgetCtrl,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (_) => setState(() {}),
        style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        decoration: InputDecoration(
          labelText: 'Budget (MMK)',
          prefixText: 'MMK  ',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final amount in _budgetPresets)
            ActionChip(
              label: Text(_compactBudget(amount)),
              onPressed: () {
                _budgetCtrl.text = amount.toString();
                setState(() {});
              },
            ),
        ],
      ),
      const SizedBox(height: 20),
      _reverseResult(rate),
    ];
  }

  String _compactBudget(int amount) {
    if (amount >= 1000000) return '${amount ~/ 1000000}M';
    return '${amount ~/ 1000}K';
  }

  Widget _weightInputs({
    required String title,
    required TextStyle? labelStyle,
    required TextEditingController kyatCtrl,
    required TextEditingController peCtrl,
    required TextEditingController ywayCtrl,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: labelStyle),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _StepperField(
                label: 'Kyat',
                burmeseLabel: 'ကျပ်',
                controller: kyatCtrl,
                enabled: enabled,
                onChanged: (_) => setState(() {}),
                onStep: (delta) => _adjust(kyatCtrl, delta * 1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StepperField(
                label: 'Pe',
                burmeseLabel: 'ပဲ',
                controller: peCtrl,
                enabled: enabled,
                onChanged: (_) => setState(() {}),
                onStep: (delta) => _adjust(peCtrl, delta * 1, max: 15),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StepperField(
                label: 'Yway',
                burmeseLabel: 'ရွေး',
                controller: ywayCtrl,
                enabled: enabled,
                onChanged: (_) => setState(() {}),
                onStep: (delta) =>
                    _adjust(ywayCtrl, delta * 0.5, max: _maxYway),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _forwardResult() {
    final itemWeight = MyanmarGoldWeight(
      kyat: _parse(_kyatCtrl),
      pe: _parse(_peCtrl),
      yway: _parse(_ywayCtrl),
      standard: widget.standard,
    );
    final alotWeight = _includeAlot
        ? MyanmarGoldWeight(
            kyat: _parse(_alotKyatCtrl),
            pe: _parse(_alotPeCtrl),
            yway: _parse(_alotYwayCtrl),
            standard: widget.standard,
          )
        : MyanmarGoldWeight(standard: widget.standard);

    final breakdown = MyanmarGoldCalculator.calculateTotalPrice(
      itemWeight: itemWeight,
      alotKyayWeight: alotWeight,
      lattKhaMmk: 0,
      sixteenPeYayRate: widget.sixteenPeYayRate,
      fifteenPeYayRate: widget.fifteenPeYayRate,
      goldQuality: _quality,
    );

    return _ResultPanel(
      title: 'Estimated value',
      subtitle:
          '${itemWeight.toEnglishString()} · '
          '${itemWeight.toDecimalKyat().toStringAsFixed(4)} kyat',
      rows: [
        _ResultRowData('Gold value', AppFormatters.mmk(breakdown.goldValueMmk)),
        if (alotWeight.toDecimalKyat() > 0)
          _ResultRowData(
            'Alot kyay (wastage)',
            AppFormatters.mmk(breakdown.alotKyayValueMmk),
          ),
        _ResultRowData(
          'Total',
          AppFormatters.mmk(breakdown.totalMmk),
          emphasized: true,
        ),
      ],
      footnote: breakdown.usedDerivedFifteenPeYayRate
          ? '15 Pe Yay derived at 15/16 of the 16 Pe Yay rate.'
          : null,
    );
  }

  Widget _reverseResult(double rate) {
    final budget = _parse(_budgetCtrl);
    final weight = MyanmarGoldCalculator.weightForBudget(
      budgetMmk: budget,
      oneKyatRate: rate,
      standard: widget.standard,
    );

    return _ResultPanel(
      title: 'Equivalent gold',
      subtitle: 'at ${AppFormatters.mmk(rate)} / kyat',
      rows: [
        _ResultRowData(
          'ကျပ် / ပဲ / ရွေး',
          weight.toBurmeseString(),
          emphasized: true,
        ),
        _ResultRowData('English', weight.toEnglishString()),
        _ResultRowData(
          'Decimal kyat',
          '${weight.toDecimalKyat().toStringAsFixed(4)} kyat',
        ),
        _ResultRowData('Grams', '${weight.toGrams().toStringAsFixed(2)} g'),
      ],
    );
  }
}

class _RateBanner extends StatelessWidget {
  const _RateBanner({
    required this.quality,
    required this.rate,
    required this.derived,
  });

  final GoldQuality quality;
  final double rate;
  final bool derived;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppPallete.gold.withValues(alpha: 0.3)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppPallete.gold.withValues(alpha: isDark ? 0.22 : 0.16),
            Theme.of(context).colorScheme.surface,
          ],
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.savings_rounded, color: AppPallete.gold),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${quality.burmeseLabel} · ${quality.label}',
                  style: textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${AppFormatters.mmk(rate)} / kyat (တစ်ကျပ်သား)',
                  style: textTheme.bodySmall?.copyWith(
                    color: textTheme.bodySmall?.color?.withValues(alpha: 0.8),
                  ),
                ),
                if (derived)
                  Text(
                    'Derived at 15/16 of the 16 Pe Yay rate',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppPallete.gold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Include alot kyay',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'အလျော့တွက် wastage added to the gold value',
                  style: textTheme.labelSmall?.copyWith(
                    color: textTheme.bodySmall?.color?.withValues(alpha: 0.65),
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

class _StepperField extends StatelessWidget {
  const _StepperField({
    required this.label,
    required this.burmeseLabel,
    required this.controller,
    required this.onStep,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final String burmeseLabel;
  final TextEditingController controller;
  final ValueChanged<double> onStep;
  final ValueChanged<String> onChanged;
  final bool enabled;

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
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.outline),
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
          ),
          child: Row(
            children: [
              _StepButton(
                icon: Icons.remove_rounded,
                onTap: enabled ? () => onStep(-1) : null,
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  enabled: enabled,
                  onChanged: onChanged,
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
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _StepButton(
                icon: Icons.add_rounded,
                onTap: enabled ? () => onStep(1) : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      color: AppPallete.gold,
      disabledColor: Theme.of(
        context,
      ).textTheme.bodySmall?.color?.withValues(alpha: 0.3),
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
    required this.title,
    required this.rows,
    this.subtitle,
    this.footnote,
  });

  final String title;
  final String? subtitle;
  final List<_ResultRowData> rows;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppPallete.gold.withValues(alpha: 0.35)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppPallete.gold.withValues(alpha: isDark ? 0.18 : 0.12),
            Theme.of(context).colorScheme.surfaceContainerHighest,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: textTheme.labelSmall?.copyWith(
                color: textTheme.bodySmall?.color?.withValues(alpha: 0.7),
              ),
            ),
          ],
          const SizedBox(height: 12),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _ResultRow(data: rows[i]),
          ],
          if (footnote != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 14,
                  color: AppPallete.gold,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    footnote!,
                    style: textTheme.labelSmall?.copyWith(
                      color: textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ResultRowData {
  const _ResultRowData(this.label, this.value, {this.emphasized = false});

  final String label;
  final String value;
  final bool emphasized;
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.data});

  final _ResultRowData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            data.label,
            style: textTheme.bodySmall?.copyWith(
              color: textTheme.bodySmall?.color?.withValues(alpha: 0.75),
              fontWeight: data.emphasized ? FontWeight.w700 : null,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            data.value,
            textAlign: TextAlign.right,
            style: data.emphasized
                ? textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppPallete.gold,
                  )
                : textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _Preset {
  const _Preset(this.label, {this.kyat = 0, this.pe = 0, this.yway = 0});

  final String label;
  final double kyat;
  final double pe;
  final double yway;
}
