import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/common/widgets/empty_state.dart';
import 'package:shwe_tin/core/common/widgets/gold_image_placeholder.dart';
import 'package:shwe_tin/core/common/widgets/language_toggle_button.dart';
import 'package:shwe_tin/core/common/widgets/section_header.dart';
import 'package:shwe_tin/core/localization/app_strings.dart';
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
        final tr = context.tr;
        final language = context.appLanguage;

        if (design == null) {
          return Scaffold(
            appBar: AppBar(
              title: Text(tr.designDetail),
              actions: const [LanguageToggleButton(), SizedBox(width: 8)],
            ),
            body: EmptyState(
              icon: Icons.search_off_rounded,
              title: tr.designNotFound,
              message: tr.designNotFoundMessage,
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
                  label: tr.category(design.category).toUpperCase(),
                  height: 280,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(32),
                  ),
                );

                return Scaffold(
                  appBar: AppBar(
                    title: Text(tr.designDetail),
                    actions: [
                      const LanguageToggleButton(),
                      IconButton(
                        tooltip: design.isFavorite
                            ? tr.removeFromSaved
                            : tr.saveDesign,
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
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _Pill(
                                  text: tr.category(design.category),
                                  icon: _categoryIcon(design.category),
                                ),
                                _Pill(
                                  text: tr.qualityLabel(design.goldQuality),
                                  icon: Icons.verified_outlined,
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              design.localizedName(language),
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.5,
                                    height: 1.4,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              tr.locallyCatalogued(
                                shop?.localizedName(language) ??
                                    tr.fallbackShopName,
                              ),
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.color
                                        ?.withValues(alpha: 0.62),
                                    height: 1.5,
                                  ),
                            ),
                            const SizedBox(height: 20),
                            _ShopLink(shop: shop),
                            const SizedBox(height: 26),
                            SectionHeader(
                              title: tr.traditionalWeight,
                              subtitle: tr.traditionalWeightSubtitle,
                            ),
                            const SizedBox(height: 12),
                            _WeightCard(design: design),
                            const SizedBox(height: 26),
                            SectionHeader(
                              title: tr.estimatedTotalPrice,
                              subtitle: breakdown == null
                                  ? tr.waitingForRate(
                                      tr.qualityLabel(design.goldQuality),
                                    )
                                  : '${tr.rateAt(tr.qualityLabel(design.goldQuality), AppFormatters.mmk(breakdown.activeRate))}'
                                        '${breakdown.usedDerivedFifteenPeYayRate ? ' · ${tr.derivedFifteenFootnote}' : ''}',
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
                                  label: Text(tr.openInCalculator),
                                ),
                              ),
                            ],
                            const SizedBox(height: 26),
                            SectionHeader(
                              title: tr.craftsmanship,
                              subtitle: tr.craftsmanshipSubtitle,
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
                                      ? tr.savedToCollection
                                      : tr.saveThisDesign,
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
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopLink extends StatelessWidget {
  const _ShopLink({required this.shop});

  final GoldShop? shop;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tr = context.tr;
    final language = context.appLanguage;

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
                      shop?.localizedName(language) ?? tr.fallbackShopName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      shop == null
                          ? tr.shopDetailsUnavailable
                          : '${tr.township(shop!.township)} · '
                                '${shop!.openingHours}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: textTheme.bodySmall?.color?.withValues(
                          alpha: 0.58,
                        ),
                        height: 1.45,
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
    final tr = context.tr;
    final myanmar = tr.isMyanmar;
    String number(double value) {
      final formatted = AppFormatters.weightNumber(value);
      return myanmar ? AppFormatters.toMyanmarDigits(formatted) : formatted;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _WeightStat(
                    label: tr.kyat,
                    value: number(design.kyat),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _WeightStat(label: tr.pe, value: number(design.pe)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _WeightStat(
                    label: tr.yway,
                    value: number(design.yway),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),
            _WeightLine(
              icon: Icons.scale_outlined,
              label: tr.itemWeightLabel,
              value: design.weight.toBurmeseString(myanmarDigits: myanmar),
              english: GoldCalculator.weightInKyatLabel(
                design,
                myanmar: myanmar,
              ),
            ),
            const SizedBox(height: 8),
            _WeightLine(
              icon: Icons.auto_fix_high_outlined,
              label: tr.alotKyayWastage,
              value: design.alotKyayWeight.toBurmeseString(
                myanmarDigits: myanmar,
              ),
              english: tr.kyatEquivalent(
                number(design.alotKyayWeight.toDecimalKyat()),
              ),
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
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                ),
              ),
              Text(
                english,
                style: textTheme.labelSmall?.copyWith(
                  color: AppPallete.gold,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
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
              height: 1.45,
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
    final tr = context.tr;
    final myanmar = tr.isMyanmar;
    final qualityLabel = tr.qualityLabel(design.goldQuality);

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
                tr.mmkPriceReceipt,
                style: textTheme.labelSmall?.copyWith(
                  color: onDark,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  height: 1.45,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (value == null)
            Text(
              tr.priceMissingMessage(qualityLabel),
              style: textTheme.bodyMedium?.copyWith(
                color: onDark.withValues(alpha: 0.78),
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            )
          else ...[
            _ReceiptRow(
              label: tr.baseGoldValue,
              value: AppFormatters.mmk(value.goldValueMmk),
              detail:
                  '${value.itemWeight.toBurmeseString(myanmarDigits: myanmar)} · '
                  '${tr.kyatEquivalent(myanmar ? AppFormatters.toMyanmarDigits(value.itemWeight.toDecimalKyat().toStringAsFixed(3)) : value.itemWeight.toDecimalKyat().toStringAsFixed(3))}',
            ),
            const SizedBox(height: 12),
            _ReceiptRow(
              label: tr.alotKyayCost,
              value: AppFormatters.mmk(value.alotKyayValueMmk),
              detail:
                  '${value.alotKyayWeight.toBurmeseString(myanmarDigits: myanmar)} '
                  '(${tr.wastage})',
            ),
            const SizedBox(height: 12),
            _ReceiptRow(
              label: tr.lattKhaFee,
              value: AppFormatters.mmk(value.lattKhaMmk),
              detail: tr.flatCraftsmanship,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1, color: AppPallete.onyx),
            ),
            Text(
              tr.totalEstimatedUpper,
              style: textTheme.labelSmall?.copyWith(
                color: onDark,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
                height: 1.45,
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
              '${tr.receiptRounded(qualityLabel, AppFormatters.mmk(value.activeRate))}'
              '${value.usedDerivedFifteenPeYayRate ? ' ${tr.derivedFifteenFootnote}' : ''}',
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
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: textTheme.labelSmall?.copyWith(
                  color: onDark.withValues(alpha: 0.66),
                  height: 1.45,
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
