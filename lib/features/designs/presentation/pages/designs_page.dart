import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/common/widgets/app_refresh_indicator.dart';
import 'package:shwe_tin/core/common/widgets/empty_state.dart';
import 'package:shwe_tin/core/common/widgets/section_header.dart';
import 'package:shwe_tin/core/common/widgets/skeleton_switcher.dart';
import 'package:shwe_tin/core/localization/app_strings.dart';
import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/features/designs/presentation/cubit/gold_design_cubit.dart';
import 'package:shwe_tin/features/designs/presentation/cubit/gold_design_state.dart';
import 'package:shwe_tin/features/designs/presentation/pages/design_detail_page.dart';
import 'package:shwe_tin/features/designs/presentation/widgets/design_grid.dart';
import 'package:shwe_tin/features/designs/presentation/widgets/design_grid_skeleton.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_calculator_input.dart';
import 'package:shwe_tin/features/shops/presentation/cubit/gold_shop_cubit.dart';
import 'package:shwe_tin/features/shops/presentation/cubit/gold_shop_state.dart';

class DesignsPage extends StatefulWidget {
  const DesignsPage({super.key, this.onOpenCalculator});

  final ValueChanged<GoldCalculatorInput>? onOpenCalculator;

  @override
  State<DesignsPage> createState() => _DesignsPageState();
}

class _DesignsPageState extends State<DesignsPage> {
  bool _filtering = false;
  int _filterGeneration = 0;

  Future<void> _selectCategory(String category, String selected) async {
    if (category == selected) return;

    setState(() => _filtering = true);
    context.read<GoldDesignCubit>().selectCategory(category);

    final generation = ++_filterGeneration;
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted || generation != _filterGeneration) return;
    setState(() => _filtering = false);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GoldDesignCubit, GoldDesignState>(
      builder: (context, state) {
        if (state.status == GoldDesignStatus.failure && state.designs.isEmpty) {
          final tr = context.tr;
          return EmptyState(
            icon: Icons.diamond_outlined,
            title: tr.showcaseUnavailable,
            message: state.errorMessage ?? tr.showcaseUnavailableMessage,
            action: FilledButton.icon(
              onPressed: () => context.read<GoldDesignCubit>().loadDesigns(),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(tr.tryAgain),
            ),
          );
        }

        final designs = state.filteredDesigns;
        final showSkeleton =
            state.isRefreshing || state.isLoading || _filtering;
        final tr = context.tr;

        return AppRefreshIndicator(
          onRefresh: () => _refreshDesigns(context),
          child: ListView(
            physics: kFeedScrollPhysics,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              SectionHeader(
                title: tr.goldDesignShowcase,
                subtitle: tr.craftedInYangon(state.designs.length),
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
                    tr.catalogue,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppPallete.gold,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      height: 1.45,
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
                          label: Text(tr.category(category)),
                          selected: state.selectedCategory == category,
                          onSelected: (_) =>
                              _selectCategory(category, state.selectedCategory),
                          labelStyle: TextStyle(
                            color: state.selectedCategory == category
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
              const SizedBox(height: 16),
              SkeletonSwitcher(
                loading: showSkeleton,
                skeleton: const DesignGridSkeleton(),
                child: designs.isEmpty
                    ? EmptyState(
                        icon: Icons.search_off_rounded,
                        title: tr.noDesignsInCategory,
                        message: tr.noDesignsMessage,
                        action: OutlinedButton(
                          onPressed: () =>
                              _selectCategory('All', state.selectedCategory),
                          child: Text(tr.showAllDesigns),
                        ),
                      )
                    : BlocBuilder<GoldShopCubit, GoldShopState>(
                        builder: (context, shopState) {
                          return DesignGrid(
                            designs: designs,
                            heroTagPrefix: 'designs',
                            shopNameFor: (shopId) {
                              final shop = shopState.shopById(shopId);
                              return shop?.localizedName(context.appLanguage) ??
                                  tr.fallbackShopName;
                            },
                            onTapDesign: (design) {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => DesignDetailPage(
                                    designId: design.id,
                                    heroTag: 'designs_${design.id}',
                                    onOpenCalculator: widget.onOpenCalculator,
                                  ),
                                ),
                              );
                            },
                            onToggleFavorite: (design) {
                              context.read<GoldDesignCubit>().toggleFavorite(
                                design.id,
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Reloads the catalogue and favourite flags straight from `gold_designs_box`
/// while keeping the skeleton visible for roughly 700ms.
Future<void> _refreshDesigns(BuildContext context) async {
  final cubit = context.read<GoldDesignCubit>();
  await Future.wait([
    cubit.loadDesigns(),
    Future<void>.delayed(const Duration(milliseconds: 700)),
  ]);
}
