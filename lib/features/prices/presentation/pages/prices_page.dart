import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/common/widgets/empty_state.dart';
import 'package:shwe_tin/core/common/widgets/gold_image_placeholder.dart';
import 'package:shwe_tin/core/common/widgets/loader.dart';
import 'package:shwe_tin/core/common/widgets/section_header.dart';
import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/core/utils/app_formatters.dart';
import 'package:shwe_tin/core/utils/gold_calculator.dart';
import 'package:shwe_tin/core/utils/myanmar_gold_calculator.dart';
import 'package:shwe_tin/features/designs/domain/entities/gold_design.dart';
import 'package:shwe_tin/features/designs/presentation/cubit/gold_design_cubit.dart';
import 'package:shwe_tin/features/designs/presentation/cubit/gold_design_state.dart';
import 'package:shwe_tin/features/designs/presentation/pages/design_detail_page.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_calculator_input.dart';
import 'package:shwe_tin/features/prices/presentation/cubit/gold_price_cubit.dart';
import 'package:shwe_tin/features/prices/presentation/cubit/gold_price_state.dart';
import 'package:shwe_tin/features/prices/presentation/widgets/gold_price_trend_chart_card.dart';
import 'package:shwe_tin/features/prices/presentation/widgets/price_card.dart';

/// Market overview tab.
///
/// Deliberately focused on prices: ticker cards, a one-line calculator bridge,
/// the 7-day trend chart, and a compact featured-design carousel. The full
/// calculator and unit breakdown live on the dedicated calculator tab.
class PricesPage extends StatelessWidget {
  const PricesPage({super.key, this.onOpenCalculator, this.onOpenDesigns});

  /// Opens the calculator tab; an optional input pre-fills it.
  final ValueChanged<GoldCalculatorInput?>? onOpenCalculator;

  /// Switches to the Designs tab ("View All").
  final VoidCallback? onOpenDesigns;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GoldPriceCubit, GoldPriceState>(
      builder: (context, state) {
        if (state.status == GoldPriceStatus.loading && state.prices.isEmpty) {
          return const Loader();
        }

        if (state.status == GoldPriceStatus.failure && state.prices.isEmpty) {
          return EmptyState(
            icon: Icons.cloud_off_rounded,
            title: 'Prices unavailable',
            message:
                state.errorMessage ??
                'The local price cache could not be read. Please try again.',
            action: FilledButton.icon(
              onPressed: () => context.read<GoldPriceCubit>().loadPrices(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          );
        }

        return RefreshIndicator(
          color: AppPallete.gold,
          backgroundColor: Theme.of(
            context,
          ).colorScheme.surfaceContainerHighest,
          onRefresh: context.read<GoldPriceCubit>().refreshPrices,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              _MarketStrip(state: state),
              if (state.errorMessage != null) ...[
                const SizedBox(height: 14),
                _InlineError(message: state.errorMessage!),
              ],
              const SizedBox(height: 18),
              if (state.globalPrice != null)
                PriceCard(price: state.globalPrice!),
              const SizedBox(height: 24),
              SectionHeader(
                title: 'Myanmar Gold',
                subtitle: 'Yangon market rates per tical (kyat thar)',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppPallete.gold.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'MMK',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppPallete.gold,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (state.sixteenPeYayPrice != null)
                PriceCard(price: state.sixteenPeYayPrice!, highlighted: true),
              const SizedBox(height: 12),
              if (state.fifteenPeYayPrice != null)
                PriceCard(price: state.fifteenPeYayPrice!),
              const SizedBox(height: 14),
              _CalculatorPill(
                rate: state.rateFor(GoldQuality.sixteenPeYay),
                onTap: () => onOpenCalculator?.call(null),
              ),
              const SizedBox(height: 22),
              GoldPriceTrendChartCard(entries: state.sortedHistory),
              const SizedBox(height: 26),
              _FeaturedDesignsSection(
                onOpenDesigns: onOpenDesigns,
                onOpenCalculator: onOpenCalculator,
              ),
              const SizedBox(height: 22),
              Text(
                'Reference rates only. Local shop quotes may vary with weight, '
                'craftsmanship, and stone setting.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(
                    context,
                  ).textTheme.bodySmall?.color?.withValues(alpha: 0.45),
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

class _MarketStrip extends StatelessWidget {
  const _MarketStrip({required this.state});

  final GoldPriceState state;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final updated = state.lastUpdated == null
        ? 'Not yet updated'
        : AppFormatters.timestamp(state.lastUpdated!);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MARKET OVERVIEW',
                style: textTheme.labelSmall?.copyWith(
                  color: AppPallete.gold,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    size: 12,
                    color: textTheme.bodySmall?.color?.withValues(alpha: 0.5),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      'Offline-ready · $updated',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(
                        color: textTheme.bodySmall?.color?.withValues(
                          alpha: 0.55,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Refresh prices',
          onPressed: state.isRefreshing
              ? null
              : () => context.read<GoldPriceCubit>().refreshPrices(),
          style: IconButton.styleFrom(foregroundColor: AppPallete.gold),
          icon: state.isRefreshing
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh_rounded, size: 21),
        ),
      ],
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppPallete.negative.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppPallete.negative,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppPallete.negative),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalculatorPill extends StatelessWidget {
  const _CalculatorPill({required this.rate, required this.onTap});

  /// Live 16 Pe Yay MMK-per-tical rate, when available.
  final double? rate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final oneYway = rate == null
        ? null
        : rate! / YwayStandard.yangon128.ywayPerKyat;

    return Material(
      color: AppPallete.gold.withValues(alpha: 0.11),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              const Icon(
                Icons.calculate_outlined,
                size: 17,
                color: AppPallete.gold,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: oneYway == null
                            ? 'Tap Calculator for live unit rates'
                            : '1 Yway = ',
                      ),
                      if (oneYway != null)
                        TextSpan(
                          text: AppFormatters.mmk(oneYway),
                          style: const TextStyle(
                            color: AppPallete.gold,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      if (oneYway != null)
                        const TextSpan(
                          text: '  ·  Tap Calculator for full breakdown',
                        ),
                    ],
                  ),
                  style: textTheme.labelMedium?.copyWith(height: 1.35),
                ),
              ),
              const SizedBox(width: 5),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppPallete.gold,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedDesignsSection extends StatelessWidget {
  const _FeaturedDesignsSection({
    required this.onOpenDesigns,
    required this.onOpenCalculator,
  });

  final VoidCallback? onOpenDesigns;
  final ValueChanged<GoldCalculatorInput?>? onOpenCalculator;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GoldDesignCubit, GoldDesignState>(
      builder: (context, state) {
        final featured = state.designs.take(6).toList();
        if (featured.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Featured Gold Designs',
              subtitle: 'Hand-picked Yangon craftsmanship',
              trailing: TextButton(
                onPressed: onOpenDesigns,
                style: TextButton.styleFrom(
                  foregroundColor: AppPallete.gold,
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('View All'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 214,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.zero,
                itemCount: featured.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final design = featured[index];
                  return SizedBox(
                    width: 168,
                    child: _FeaturedDesignCard(
                      design: design,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DesignDetailPage(
                              designId: design.id,
                              onOpenCalculator: onOpenCalculator,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FeaturedDesignCard extends StatelessWidget {
  const _FeaturedDesignCard({required this.design, required this.onTap});

  final GoldDesign design;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: GoldImagePlaceholder(
                icon: _categoryIcon(design.category),
                label: design.category.toUpperCase(),
                borderRadius: BorderRadius.zero,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    design.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${design.category} · ${design.goldQuality}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: AppPallete.gold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    GoldCalculator.weightLabel(design),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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
