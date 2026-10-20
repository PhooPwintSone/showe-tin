import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/common/widgets/app_refresh_indicator.dart';
import 'package:shwe_tin/core/common/widgets/empty_state.dart';
import 'package:shwe_tin/core/common/widgets/gold_image_placeholder.dart';
import 'package:shwe_tin/core/common/widgets/section_header.dart';
import 'package:shwe_tin/core/common/widgets/skeleton_switcher.dart';
import 'package:shwe_tin/core/localization/app_strings.dart';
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
import 'package:shwe_tin/features/prices/presentation/widgets/home_price_skeleton.dart';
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
        if (state.status == GoldPriceStatus.failure && state.prices.isEmpty) {
          final tr = context.tr;
          return EmptyState(
            icon: Icons.cloud_off_rounded,
            title: tr.pricesUnavailable,
            message: state.errorMessage ?? tr.pricesUnavailableMessage,
            action: FilledButton.icon(
              onPressed: () => context.read<GoldPriceCubit>().loadPrices(),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(tr.tryAgain),
            ),
          );
        }

        final showSkeleton =
            state.isRefreshing || (state.isLoading && state.prices.isEmpty);

        return AppRefreshIndicator(
          onRefresh: () => _refreshMarket(context),
          child: ListView(
            physics: kFeedScrollPhysics,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              SkeletonSwitcher(
                loading: showSkeleton,
                skeleton: const HomePriceSkeleton(),
                child: _HomeContent(
                  state: state,
                  onOpenCalculator: onOpenCalculator,
                  onOpenDesigns: onOpenDesigns,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({
    required this.state,
    this.onOpenCalculator,
    this.onOpenDesigns,
  });

  final GoldPriceState state;
  final ValueChanged<GoldCalculatorInput?>? onOpenCalculator;
  final VoidCallback? onOpenDesigns;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MarketStrip(state: state),
        if (state.errorMessage != null) ...[
          const SizedBox(height: 14),
          _InlineError(message: state.errorMessage!),
        ],
        const SizedBox(height: 18),
        if (state.globalPrice != null) PriceCard(price: state.globalPrice!),
        const SizedBox(height: 24),
        SectionHeader(
          title: tr.myanmarGoldPrice,
          subtitle: tr.yangonMarketRates,
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppPallete.gold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              tr.mmk,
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
          tr.referenceDisclaimer,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(
              context,
            ).textTheme.bodySmall?.color?.withValues(alpha: 0.45),
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _MarketStrip extends StatelessWidget {
  const _MarketStrip({required this.state});

  final GoldPriceState state;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tr = context.tr;
    final updated = state.lastUpdated == null
        ? tr.notYetUpdated
        : AppFormatters.timestamp(state.lastUpdated!);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr.marketOverview,
                style: textTheme.labelSmall?.copyWith(
                  color: AppPallete.gold,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                  height: 1.4,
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
                      '${tr.offlineReady} · $updated',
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
        IconButton(
          tooltip: tr.refreshPricesTooltip,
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
    final tr = context.tr;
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
                            ? tr.calculatorLivePrompt
                            : tr.oneYwayEquals,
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
                        TextSpan(text: tr.calculatorBreakdownPrompt),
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
    final tr = context.tr;
    return BlocBuilder<GoldDesignCubit, GoldDesignState>(
      builder: (context, state) {
        final featured = state.designs.take(6).toList();
        if (featured.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: tr.featuredGoldDesigns,
              subtitle: tr.handPickedYangon,
              trailing: TextButton(
                onPressed: onOpenDesigns,
                style: TextButton.styleFrom(
                  foregroundColor: AppPallete.gold,
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(tr.viewAll),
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
    final tr = context.tr;
    final language = context.appLanguage;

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
                label: tr.category(design.category).toUpperCase(),
                borderRadius: BorderRadius.zero,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    design.localizedName(language),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${tr.category(design.category)} · '
                    '${tr.qualityLabel(design.goldQuality)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: AppPallete.gold,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    GoldCalculator.weightLabel(
                      design,
                      myanmar: language.isMyanmar,
                    ),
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

/// Feed-style refresh: hold the spinner for a beat, simulate a live market
/// update in `gold_prices_box` (which also upserts today's history row), then
/// confirm with a floating gold toast.
Future<void> _refreshMarket(BuildContext context) async {
  final cubit = context.read<GoldPriceCubit>();
  final tr = context.tr;
  final isDark = Theme.of(context).brightness == Brightness.dark;

  await Future.wait([
    cubit.refreshPrices(),
    Future<void>.delayed(const Duration(milliseconds: 700)),
  ]);
  if (!context.mounted) return;

  final failed = cubit.state.errorMessage != null;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        elevation: 4,
        duration: const Duration(seconds: 2),
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: AppPallete.gold.withValues(alpha: 0.35)),
        ),
        content: Row(
          children: [
            Icon(
              failed ? Icons.error_outline_rounded : Icons.check_circle_rounded,
              color: AppPallete.gold,
              size: 19,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                failed ? tr.couldNotUpdatePrices : tr.updatedJustNow,
                style: TextStyle(
                  color: isDark ? Colors.white : AppPallete.onyx,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}
