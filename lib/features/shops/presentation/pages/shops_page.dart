import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/common/widgets/empty_state.dart';
import 'package:shwe_tin/core/common/widgets/loader.dart';
import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/features/shops/presentation/cubit/gold_shop_cubit.dart';
import 'package:shwe_tin/features/shops/presentation/cubit/gold_shop_state.dart';
import 'package:shwe_tin/features/shops/presentation/pages/shop_detail_page.dart';
import 'package:shwe_tin/features/shops/presentation/widgets/shop_card.dart';

class ShopsPage extends StatelessWidget {
  const ShopsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GoldShopCubit, GoldShopState>(
      builder: (context, state) {
        if (state.status == GoldShopStatus.loading && state.shops.isEmpty) {
          return const Loader();
        }

        if (state.status == GoldShopStatus.failure && state.shops.isEmpty) {
          return EmptyState(
            icon: Icons.storefront_outlined,
            title: 'Shops unavailable',
            message:
                state.errorMessage ??
                'The local Yangon shop directory could not be read.',
            action: FilledButton.icon(
              onPressed: () => context.read<GoldShopCubit>().loadShops(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          );
        }

        final shops = state.filteredShops;
        final textTheme = Theme.of(context).textTheme;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Text(
              'Yangon Gold Shops',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Search by name, street, or township.',
              style: textTheme.bodySmall?.copyWith(
                color: textTheme.bodySmall?.color?.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              textInputAction: TextInputAction.search,
              onChanged: context.read<GoldShopCubit>().search,
              decoration: const InputDecoration(
                hintText: 'Search shops or townships',
                prefixIcon: Icon(Icons.search_rounded),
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
                      label: const Text('All townships'),
                      selected: state.selectedTownship == null,
                      onSelected: (_) =>
                          context.read<GoldShopCubit>().filterByTownship(null),
                      labelStyle: TextStyle(
                        color: state.selectedTownship == null
                            ? AppPallete.gold
                            : null,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  for (final township in state.townships)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(township),
                        selected: state.selectedTownship == township,
                        onSelected: (_) => context
                            .read<GoldShopCubit>()
                            .filterByTownship(township),
                        labelStyle: TextStyle(
                          color: state.selectedTownship == township
                              ? AppPallete.gold
                              : null,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text(
                  '${shops.length} ${shops.length == 1 ? 'shop' : 'shops'}',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Text(
                  'Open today',
                  style: textTheme.labelSmall?.copyWith(
                    color: AppPallete.positive,
                    fontWeight: FontWeight.w700,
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
                title: 'No shops match your search',
                message: 'Try a different name or clear the township filter.',
                action: OutlinedButton(
                  onPressed: () {
                    context.read<GoldShopCubit>().search('');
                    context.read<GoldShopCubit>().filterByTownship(null);
                  },
                  child: const Text('Clear filters'),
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
                          builder: (_) => ShopDetailPage(shopId: shop.id),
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
