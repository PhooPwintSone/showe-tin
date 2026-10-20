import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/common/widgets/empty_state.dart';
import 'package:shwe_tin/core/common/widgets/loader.dart';
import 'package:shwe_tin/core/common/widgets/section_header.dart';
import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/features/designs/presentation/cubit/gold_design_cubit.dart';
import 'package:shwe_tin/features/designs/presentation/cubit/gold_design_state.dart';
import 'package:shwe_tin/features/designs/presentation/pages/design_detail_page.dart';
import 'package:shwe_tin/features/designs/presentation/widgets/design_grid.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_calculator_input.dart';
import 'package:shwe_tin/features/shops/presentation/cubit/gold_shop_cubit.dart';
import 'package:shwe_tin/features/shops/presentation/cubit/gold_shop_state.dart';

class DesignsPage extends StatelessWidget {
  const DesignsPage({super.key, this.onOpenCalculator});

  final ValueChanged<GoldCalculatorInput>? onOpenCalculator;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GoldDesignCubit, GoldDesignState>(
      builder: (context, state) {
        if (state.status == GoldDesignStatus.loading && state.designs.isEmpty) {
          return const Loader();
        }

        if (state.status == GoldDesignStatus.failure && state.designs.isEmpty) {
          return EmptyState(
            icon: Icons.diamond_outlined,
            title: 'Showcase unavailable',
            message:
                state.errorMessage ??
                'The local design catalogue could not be read.',
            action: FilledButton.icon(
              onPressed: () => context.read<GoldDesignCubit>().loadDesigns(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          );
        }

        final designs = state.filteredDesigns;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            SectionHeader(
              title: 'Gold Design Showcase',
              subtitle: 'Crafted in Yangon · ${state.designs.length} pieces',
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
                  'CATALOGUE',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppPallete.gold,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final category in state.categories)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: state.selectedCategory == category,
                        onSelected: (_) => context
                            .read<GoldDesignCubit>()
                            .selectCategory(category),
                        labelStyle: TextStyle(
                          color: state.selectedCategory == category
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
            const SizedBox(height: 16),
            if (designs.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No designs in this category',
                message:
                    'Try another category to explore the Yangon collection.',
                action: OutlinedButton(
                  onPressed: () =>
                      context.read<GoldDesignCubit>().selectCategory('All'),
                  child: const Text('Show all designs'),
                ),
              )
            else
              BlocBuilder<GoldShopCubit, GoldShopState>(
                builder: (context, shopState) {
                  return DesignGrid(
                    designs: designs,
                    heroTagPrefix: 'designs',
                    shopNameFor: (shopId) =>
                        shopState.shopById(shopId)?.name ?? 'Yangon Gold Shop',
                    onTapDesign: (design) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => DesignDetailPage(
                            designId: design.id,
                            heroTag: 'designs_${design.id}',
                            onOpenCalculator: onOpenCalculator,
                          ),
                        ),
                      );
                    },
                    onToggleFavorite: (design) {
                      context.read<GoldDesignCubit>().toggleFavorite(design.id);
                    },
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
