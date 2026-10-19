import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/common/widgets/empty_state.dart';
import 'package:shwe_tin/core/common/widgets/loader.dart';
import 'package:shwe_tin/core/common/widgets/section_header.dart';
import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/core/utils/app_formatters.dart';
import 'package:shwe_tin/features/prices/presentation/cubit/gold_price_cubit.dart';
import 'package:shwe_tin/features/prices/presentation/cubit/gold_price_state.dart';
import 'package:shwe_tin/features/prices/presentation/widgets/gold_price_trend_chart_card.dart';
import 'package:shwe_tin/features/prices/presentation/widgets/gold_unit_converter_sheet.dart';
import 'package:shwe_tin/features/prices/presentation/widgets/price_card.dart';
import 'package:shwe_tin/features/prices/presentation/widgets/quick_unit_rate_grid.dart';

class PricesPage extends StatelessWidget {
  const PricesPage({super.key});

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
              _MarketHeader(state: state),
              if (state.errorMessage != null) ...[
                const SizedBox(height: 14),
                _InlineError(message: state.errorMessage!),
              ],
              const SizedBox(height: 22),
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
              const SizedBox(height: 24),
              if (state.sixteenPeYayPrice != null) ...[
                QuickUnitRateGrid(
                  sixteenPeYayRate: state.sixteenPeYayPrice!.sellPrice,
                  fifteenPeYayRate: state.fifteenPeYayPrice?.sellPrice,
                ),
                const SizedBox(height: 24),
              ],
              GoldPriceTrendChartCard(entries: state.sortedHistory),
              const SizedBox(height: 22),
              _CalculatorHint(
                sixteenPeYayRate: state.sixteenPeYayPrice?.sellPrice,
                fifteenPeYayRate: state.fifteenPeYayPrice?.sellPrice,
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

class _MarketHeader extends StatelessWidget {
  const _MarketHeader({required this.state});

  final GoldPriceState state;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppPallete.gold.withValues(alpha: 0.22)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppPallete.gold.withValues(alpha: isDark ? 0.22 : 0.30),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppPallete.onyx.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 13,
                      color: AppPallete.gold,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'OFFLINE READY',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppPallete.gold,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Icon(
                Icons.auto_awesome_rounded,
                color: AppPallete.gold.withValues(alpha: 0.7),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Text(
            'YANGON GOLD\nINDEX',
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'A local snapshot of global and Myanmar gold rates.',
            style: textTheme.bodyMedium?.copyWith(
              color: textTheme.bodyMedium?.color?.withValues(alpha: 0.66),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LAST UPDATED',
                      style: textTheme.labelSmall?.copyWith(
                        color: textTheme.bodySmall?.color?.withValues(
                          alpha: 0.55,
                        ),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      state.lastUpdated == null
                          ? 'Not yet updated'
                          : AppFormatters.timestamp(state.lastUpdated!),
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: state.isRefreshing
                    ? null
                    : () => context.read<GoldPriceCubit>().refreshPrices(),
                icon: state.isRefreshing
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh_rounded, size: 18),
                label: Text(state.isRefreshing ? 'Refreshing' : 'Refresh'),
              ),
            ],
          ),
        ],
      ),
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

class _CalculatorHint extends StatelessWidget {
  const _CalculatorHint({this.sixteenPeYayRate, this.fifteenPeYayRate});

  final double? sixteenPeYayRate;
  final double? fifteenPeYayRate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rate = sixteenPeYayRate;
    final canConvert = rate != null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: canConvert
            ? () => showGoldUnitConverterSheet(
                context,
                sixteenPeYayRate: rate,
                fifteenPeYayRate: fifteenPeYayRate,
              )
            : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                  Icons.calculate_outlined,
                  color: AppPallete.gold,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kyat / Pe / Yway calculator',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Tap to convert any weight into MMK, or work backwards '
                      'from a budget at the live 16 or 15 Pe Yay rate.',
                      style: textTheme.bodySmall?.copyWith(
                        color: textTheme.bodySmall?.color?.withValues(
                          alpha: 0.6,
                        ),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: canConvert
                    ? AppPallete.gold
                    : textTheme.bodySmall?.color?.withValues(alpha: 0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
