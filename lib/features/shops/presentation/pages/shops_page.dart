import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/common/widgets/app_refresh_indicator.dart';
import 'package:shwe_tin/core/common/widgets/empty_state.dart';
import 'package:shwe_tin/core/common/widgets/skeleton_switcher.dart';
import 'package:shwe_tin/core/localization/app_strings.dart';
import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/features/shops/presentation/cubit/gold_shop_cubit.dart';
import 'package:shwe_tin/features/shops/presentation/cubit/gold_shop_state.dart';
import 'package:shwe_tin/features/shops/presentation/pages/shop_detail_page.dart';
import 'package:shwe_tin/features/shops/presentation/widgets/shop_card.dart';
import 'package:shwe_tin/features/shops/presentation/widgets/shop_list_skeleton.dart';

class ShopsPage extends StatefulWidget {
  const ShopsPage({super.key});

  @override
  State<ShopsPage> createState() => _ShopsPageState();
}

class _ShopsPageState extends State<ShopsPage> {
  bool _filtering = false;
  int _filterGeneration = 0;

  Future<void> _selectTownship(String? township, String? selected) async {
    if (township == selected) return;

    setState(() => _filtering = true);
    context.read<GoldShopCubit>().filterByTownship(township);

    final generation = ++_filterGeneration;
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted || generation != _filterGeneration) return;
    setState(() => _filtering = false);
  }

  Future<void> _clearFilters() async {
    setState(() => _filtering = true);
    context.read<GoldShopCubit>().search('');
    context.read<GoldShopCubit>().filterByTownship(null);

    final generation = ++_filterGeneration;
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted || generation != _filterGeneration) return;
    setState(() => _filtering = false);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GoldShopCubit, GoldShopState>(
      builder: (context, state) {
        final tr = context.tr;
        if (state.status == GoldShopStatus.failure && state.shops.isEmpty) {
          return EmptyState(
            icon: Icons.storefront_outlined,
            title: tr.shopsUnavailable,
            message: state.errorMessage ?? tr.shopsUnavailableMessage,
            action: FilledButton.icon(
              onPressed: () => context.read<GoldShopCubit>().loadShops(),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(tr.tryAgain),
            ),
          );
        }

        final shops = state.filteredShops;
        final showSkeleton =
            state.isRefreshing || state.isLoading || _filtering;
        final textTheme = Theme.of(context).textTheme;

        return AppRefreshIndicator(
          onRefresh: () => _refreshShops(context),
          child: ListView(
            physics: kFeedScrollPhysics,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              Text(
                tr.yangonGoldShops,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.4,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                tr.searchBy,
                style: textTheme.bodySmall?.copyWith(
                  color: textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                textInputAction: TextInputAction.search,
                onChanged: context.read<GoldShopCubit>().search,
                decoration: InputDecoration(
                  hintText: tr.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(tr.allTownships),
                        selected: state.selectedTownship == null,
                        onSelected: (_) =>
                            _selectTownship(null, state.selectedTownship),
                        labelStyle: TextStyle(
                          color: state.selectedTownship == null
                              ? AppPallete.gold
                              : null,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                    ),
                    for (final township in state.townships)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(tr.township(township)),
                          selected: state.selectedTownship == township,
                          onSelected: (_) =>
                              _selectTownship(township, state.selectedTownship),
                          labelStyle: TextStyle(
                            color: state.selectedTownship == township
                                ? AppPallete.gold
                                : null,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            height: 1.45,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SkeletonSwitcher(
                loading: showSkeleton,
                skeleton: const ShopListSkeleton(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          tr.shopCount(shops.length),
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.4,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          tr.openToday,
                          style: textTheme.labelSmall?.copyWith(
                            color: AppPallete.positive,
                            fontWeight: FontWeight.w700,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Container(
                          height: 7,
                          width: 7,
                          decoration: const BoxDecoration(
                            color: AppPallete.positive,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (shops.isEmpty)
                      EmptyState(
                        icon: Icons.search_off_rounded,
                        title: tr.noShopsMatch,
                        message: tr.noShopsMatchMessage,
                        action: OutlinedButton(
                          onPressed: _clearFilters,
                          child: Text(tr.clearFilters),
                        ),
                      )
                    else
                      for (final shop in shops)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ShopCard(
                            shop: shop,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      ShopDetailPage(shopId: shop.id),
                                ),
                              );
                            },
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
  }
}

/// Reloads the Yangon directory and its filters from `gold_shops_box` while
/// keeping the skeleton visible for roughly 700ms.
Future<void> _refreshShops(BuildContext context) async {
  final cubit = context.read<GoldShopCubit>();
  await Future.wait([
    cubit.loadShops(),
    Future<void>.delayed(const Duration(milliseconds: 700)),
  ]);
}
