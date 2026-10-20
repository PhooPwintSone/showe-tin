import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/common/widgets/empty_state.dart';
import 'package:shwe_tin/core/common/widgets/gold_image_placeholder.dart';
import 'package:shwe_tin/core/common/widgets/language_toggle_button.dart';
import 'package:shwe_tin/core/common/widgets/loader.dart';
import 'package:shwe_tin/core/common/widgets/section_header.dart';
import 'package:shwe_tin/core/localization/app_strings.dart';
import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/features/designs/presentation/cubit/gold_design_cubit.dart';
import 'package:shwe_tin/features/designs/presentation/cubit/gold_design_state.dart';
import 'package:shwe_tin/features/designs/presentation/pages/design_detail_page.dart';
import 'package:shwe_tin/features/designs/presentation/widgets/design_grid.dart';
import 'package:shwe_tin/features/shops/domain/entities/gold_shop.dart';
import 'package:shwe_tin/features/shops/presentation/cubit/gold_shop_cubit.dart';
import 'package:shwe_tin/features/shops/presentation/cubit/gold_shop_state.dart';

class ShopDetailPage extends StatelessWidget {
  const ShopDetailPage({super.key, required this.shopId});

  final String shopId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GoldShopCubit, GoldShopState>(
      builder: (context, state) {
        final shop = state.shopById(shopId);
        final tr = context.tr;
        final language = context.appLanguage;
        final appBarActions = const [
          LanguageToggleButton(),
          SizedBox(width: 8),
        ];

        if (shop == null) {
          if (state.status == GoldShopStatus.loading) {
            return Scaffold(
              appBar: AppBar(
                title: Text(tr.shopProfile),
                actions: appBarActions,
              ),
              body: const Loader(),
            );
          }
          return Scaffold(
            appBar: AppBar(title: Text(tr.shopProfile), actions: appBarActions),
            body: EmptyState(
              icon: Icons.storefront_outlined,
              title: tr.shopNotFound,
              message: tr.shopNotFoundMessage,
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(title: Text(tr.shopProfile), actions: appBarActions),
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              GoldImagePlaceholder(
                icon: Icons.storefront_rounded,
                label: shop.localizedTownship(language).toUpperCase(),
                height: 190,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.localizedName(language),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                            height: 1.4,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppPallete.gold.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        tr.townshipLabel(shop.township),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppPallete.gold,
                          fontWeight: FontWeight.w800,
                          height: 1.45,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _ContactCard(shop: shop),
                    const SizedBox(height: 26),
                    _ShopDesigns(shop: shop),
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

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.shop});

  final GoldShop shop;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final language = context.appLanguage;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _InfoRow(
              icon: Icons.location_on_outlined,
              label: tr.address,
              value: shop.localizedAddress(language),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1),
            ),
            _InfoRow(
              icon: Icons.phone_outlined,
              label: tr.phone,
              value: shop.phone,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1),
            ),
            _InfoRow(
              icon: Icons.schedule_rounded,
              label: tr.openingHours,
              value: shop.openingHours,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 38,
          width: 38,
          decoration: BoxDecoration(
            color: AppPallete.gold.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 19, color: AppPallete.gold),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: textTheme.labelSmall?.copyWith(
                  color: textTheme.bodySmall?.color?.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShopDesigns extends StatelessWidget {
  const _ShopDesigns({required this.shop});

  final GoldShop shop;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final language = context.appLanguage;

    return BlocBuilder<GoldDesignCubit, GoldDesignState>(
      builder: (context, state) {
        final designs = state.designsForShop(shop.id);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: tr.designsAtShop,
              subtitle: designs.isEmpty
                  ? tr.noCataloguePieces
                  : tr.cataloguePieces(designs.length),
            ),
            const SizedBox(height: 12),
            if (designs.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(
                    tr.noShowcaseDesigns,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                ),
              )
            else
              DesignGrid(
                designs: designs,
                shopNameFor: (_) => shop.localizedName(language),
                showShopName: false,
                onTapDesign: (design) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DesignDetailPage(designId: design.id),
                    ),
                  );
                },
                onToggleFavorite: (design) {
                  context.read<GoldDesignCubit>().toggleFavorite(design.id);
                },
              ),
          ],
        );
      },
    );
  }
}
