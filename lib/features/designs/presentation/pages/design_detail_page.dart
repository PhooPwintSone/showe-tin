import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/common/widgets/empty_state.dart';
import 'package:shwe_tin/core/common/widgets/gold_image_placeholder.dart';
import 'package:shwe_tin/core/common/widgets/section_header.dart';
import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/core/utils/app_formatters.dart';
import 'package:shwe_tin/core/utils/gold_calculator.dart';
import 'package:shwe_tin/core/utils/myanmar_gold_calculator.dart';
import 'package:shwe_tin/features/designs/domain/entities/gold_design.dart';
import 'package:shwe_tin/features/designs/presentation/cubit/gold_design_cubit.dart';
import 'package:shwe_tin/features/designs/presentation/cubit/gold_design_state.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_calculator_input.dart';
import 'package:shwe_tin/features/prices/presentation/cubit/gold_price_cubit.dart';
import 'package:shwe_tin/features/prices/presentation/cubit/gold_price_state.dart';
import 'package:shwe_tin/features/shops/domain/entities/gold_shop.dart';
import 'package:shwe_tin/features/shops/presentation/cubit/gold_shop_cubit.dart';
import 'package:shwe_tin/features/shops/presentation/cubit/gold_shop_state.dart';
import 'package:shwe_tin/features/shops/presentation/pages/shop_detail_page.dart';

class DesignDetailPage extends StatelessWidget {
  const DesignDetailPage({
    super.key,
    required this.designId,
    this.heroTag,
    this.onOpenCalculator,
  });

  final String designId;

  /// Unique Hero tag supplied by the grid that opened this page. Null renders
  /// the image without a Hero, which avoids duplicate tags across the tab
  /// shell's IndexedStack.
  final String? heroTag;

  /// Hands the design's weight, alot kyay, latt kha and quality to the
  /// dedicated calculator tab.
  final ValueChanged<GoldCalculatorInput>? onOpenCalculator;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GoldDesignCubit, GoldDesignState>(
      builder: (context, designState) {
        final design = designState.designById(designId);

        if (design == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Design detail')),
            body: const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Design not found',
              message: 'This piece is no longer in the local catalogue.',
            ),
          );
        }

        return BlocBuilder<GoldShopCubit, GoldShopState>(
          builder: (context, shopState) {
            final shop = shopState.shopById(design.shopId);

            return BlocBuilder<GoldPriceCubit, GoldPriceState>(
              builder: (context, priceState) {
                final quality = design.quality;
                final sixteenPeYayRate =
                    priceState.sixteenPeYayPrice?.sellPrice;
                final breakdown = quality == null || sixteenPeYayRate == null
                    ? null
                    : MyanmarGoldCalculator.calculateTotalPrice(
                        itemWeight: design.weight,
                        alotKyayWeight: design.alotKyayWeight,
                        lattKhaMmk: design.lattKhaMmk,
                        sixteenPeYayRate: sixteenPeYayRate,
                        fifteenPeYayRate:
                            priceState.fifteenPeYayPrice?.sellPrice,
                        goldQuality: quality,
                      );
                final image = GoldImagePlaceholder(
                  icon: _categoryIcon(design.category),
                  label: design.category.toUpperCase(),
                  height: 280,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(32),
                  ),
                );

                return Scaffold(
                  appBar: AppBar(
                    title: const Text('Design detail'),
                    actions: [
                      IconButton(
                        tooltip: design.isFavorite
                            ? 'Remove from saved'
                            : 'Save design',
                        onPressed: () => context
                            .read<GoldDesignCubit>()
                            .toggleFavorite(design.id),
                        icon: Icon(
                          design.isFavorite
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: AppPallete.gold,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                  body: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      if (heroTag == null)
                        image
                      else
                        Hero(tag: heroTag!, child: image),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                _Pill(
                                  text: design.category,
                                  icon: _categoryIcon(design.category),
                                ),
                                const SizedBox(width: 8),
                                _Pill(
                                  text: design.goldQuality,
                                  icon: Icons.verified_outlined,
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              design.title,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.5,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'A locally catalogued piece from '
                              '${shop?.name ?? 'a Yangon gold shop'}.',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.color
                                        ?.withValues(alpha: 0.62),
                                  ),
                            ),
                            const SizedBox(height: 20),
                            _ShopLink(
                              shop: shop,
                              fallbackName: 'Yangon Gold Shop',
                            ),
                            const SizedBox(height: 26),
                            const SectionHeader(
                              title: 'Traditional weight',
                              subtitle: '1 kyat = 16 pe · 1 pe = 8 yway',
                            ),
                            const SizedBox(height: 12),
                            _WeightCard(design: design),
                            const SizedBox(height: 26),
                            SectionHeader(
                              title: 'Estimated total price',
                              subtitle: breakdown == null
                                  ? 'Waiting for a local ${design.goldQuality} rate'
                                  : '${design.goldQuality} at '
                                        '${AppFormatters.mmk(breakdown.activeRate)} / tical'
                                        '${breakdown.usedDerivedFifteenPeYayRate ? ' · derived from 16 Pe Yay (15/16)' : ''}',
                            ),
                            const SizedBox(height: 12),
                            _PriceReceiptCard(
                              design: design,
                              breakdown: breakdown,
                            ),
                            if (onOpenCalculator != null) ...[
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    final input = GoldCalculatorInput(
                                      kyat: design.kyat,
                                      pe: design.pe,
                                      yway: design.yway,
                                      alotKyayKyat: design.alotKyayKyat,
                                      alotKyayPe: design.alotKyayPe,
                                      alotKyayYway: design.alotKyayYway,
                                      lattKhaMmk: design.lattKhaMmk,
                                      quality:
                                          quality ?? GoldQuality.sixteenPeYay,
                                    );
                                    Navigator.of(context).pop();
                                    onOpenCalculator!(input);
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppPallete.gold,
                                    side: BorderSide(
                                      color: AppPallete.gold.withValues(
                                        alpha: 0.5,
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                  ),
                                  icon: const Icon(Icons.calculate_outlined),
                                  label: const Text('Open in Calculator'),
                                ),
                              ),
                            ],
                            const SizedBox(height: 26),
                            const SectionHeader(
                              title: 'Craftsmanship / အလျော့တွက်',
                              subtitle: 'Making charge and waste factor note',
                            ),
                            const SizedBox(height: 12),
                            _CraftsmanshipCard(note: design.wasteFeeNote),
                            const SizedBox(height: 26),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: () => context
                                    .read<GoldDesignCubit>()
                                    .toggleFavorite(design.id),
                                icon: Icon(
                                  design.isFavorite
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_add_outlined,
                                ),
                                label: Text(
                                  design.isFavorite
                                      ? 'Saved to your collection'
                                      : 'Save this design',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  IconData _categoryIcon(String category) {
    return switch (category) {
      'Rings' => Icons.circle_outlined,
      'Necklaces' => Icons.workspaces_outline,
      'Bracelets' => Icons.watch_rounded,
      'Bangles' => Icons.radio_button_unchecked_rounded,
      'Earrings' => Icons.auto_awesome_rounded,
      'Pendants' => Icons.diamond_outlined,
      _ => Icons.diamond_outlined,
    };
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppPallete.gold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppPallete.gold.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppPallete.gold),
          const SizedBox(width: 5),
          Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppPallete.gold,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopLink extends StatelessWidget {
  const _ShopLink({required this.shop, required this.fallbackName});

  final GoldShop? shop;
  final String fallbackName;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        onTap: shop == null
            ? null
            : () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ShopDetailPage(shopId: shop!.id),
                  ),
                );
              },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: AppPallete.gold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: AppPallete.gold,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop?.name ?? fallbackName,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      shop == null
                          ? 'Shop details unavailable'
                          : '${shop!.township} · ${shop!.openingHours}',
                      style: textTheme.bodySmall?.copyWith(
                        color: textTheme.bodySmall?.color?.withValues(
                          alpha: 0.58,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppPallete.gold),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeightCard extends StatelessWidget {
  const _WeightCard({required this.design});

  final GoldDesign design;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _WeightStat(
                    label: 'Kyat',
                    value: AppFormatters.weightNumber(design.kyat),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _WeightStat(
                    label: 'Pe',
                    value: AppFormatters.weightNumber(design.pe),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _WeightStat(
                    label: 'Yway',
                    value: AppFormatters.weightNumber(design.yway),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),
            _WeightLine(
              icon: Icons.scale_outlined,
              label: 'Item weight',
              value: design.weight.toBurmeseString(),
              english: GoldCalculator.weightInKyatLabel(design),
            ),
            const SizedBox(height: 8),
            _WeightLine(
              icon: Icons.auto_fix_high_outlined,
              label: 'Alot kyay (wastage)',
              value: design.alotKyayWeight.toBurmeseString(),
              english:
                  '${design.alotKyayWeight.toDecimalKyat().toStringAsFixed(3)} '
                  'kyat equivalent',
            ),
          ],
        ),
      ),
    );
  }
}

class _WeightLine extends StatelessWidget {
  const _WeightLine({
    required this.icon,
    required this.label,
    required this.value,
    required this.english,
  });

  final IconData icon;
  final String label;
  final String value;
  final String english;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: AppPallete.gold),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  color: textTheme.bodySmall?.color?.withValues(alpha: 0.55),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                english,
                style: textTheme.labelSmall?.copyWith(
                  color: AppPallete.gold,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeightStat extends StatelessWidget {
  const _WeightStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(
                context,
              ).textTheme.bodySmall?.color?.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceReceiptCard extends StatelessWidget {
  const _PriceReceiptCard({required this.design, required this.breakdown});

  final GoldDesign design;
  final GoldPriceBreakdown? breakdown;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final onDark = AppPallete.onyx;
    final value = breakdown;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppPallete.goldLight, AppPallete.gold],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long_outlined, color: onDark, size: 20),
              const SizedBox(width: 8),
              Text(
                'MMK PRICE RECEIPT',
                style: textTheme.labelSmall?.copyWith(
                  color: onDark,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (value == null)
            Text(
              'The local ${design.goldQuality} rate is missing. Open the Prices '
              'tab and refresh to recalculate this receipt.',
              style: textTheme.bodyMedium?.copyWith(
                color: onDark.withValues(alpha: 0.78),
                fontWeight: FontWeight.w600,
              ),
            )
          else ...[
            _ReceiptRow(
              label: 'Base Gold Value',
              value: AppFormatters.mmk(value.goldValueMmk),
              detail:
                  '${value.itemWeight.toBurmeseString()} · '
                  '${value.itemWeight.toDecimalKyat().toStringAsFixed(3)} kyat',
            ),
            const SizedBox(height: 12),
            _ReceiptRow(
              label: 'Alot Kyay Cost',
              value: AppFormatters.mmk(value.alotKyayValueMmk),
              detail:
                  '${value.alotKyayWeight.toBurmeseString()} '
                  '(wastage)',
            ),
            const SizedBox(height: 12),
            _ReceiptRow(
              label: 'Latt Kha Fee',
              value: AppFormatters.mmk(value.lattKhaMmk),
              detail: 'Flat craftsmanship fee',
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1, color: AppPallete.onyx),
            ),
            Text(
              'TOTAL ESTIMATED PRICE',
              style: textTheme.labelSmall?.copyWith(
                color: onDark,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                AppFormatters.mmk(value.totalMmk),
                style: textTheme.headlineMedium?.copyWith(
                  color: onDark,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Rounded to whole MMK at the ${design.goldQuality} sell rate of '
              '${AppFormatters.mmk(value.activeRate)} per tical.'
              '${value.usedDerivedFifteenPeYayRate ? ' 15 Pe Yay rate derived from the 16 Pe Yay rate at 15/16.' : ''}',
              style: textTheme.labelSmall?.copyWith(
                color: onDark.withValues(alpha: 0.68),
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    required this.detail,
  });

  final String label;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final onDark = AppPallete.onyx;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.titleSmall?.copyWith(
                  color: onDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: textTheme.labelSmall?.copyWith(
                  color: onDark.withValues(alpha: 0.66),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          textAlign: TextAlign.right,
          style: textTheme.titleMedium?.copyWith(
            color: onDark,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _CraftsmanshipCard extends StatelessWidget {
  const _CraftsmanshipCard({required this.note});

  final String note;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: AppPallete.gold.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.handyman_outlined,
                size: 20,
                color: AppPallete.gold,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                note,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
