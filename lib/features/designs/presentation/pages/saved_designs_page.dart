import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/common/widgets/app_refresh_indicator.dart';
import 'package:shwe_tin/core/common/widgets/empty_state.dart';
import 'package:shwe_tin/core/common/widgets/section_header.dart';
import 'package:shwe_tin/core/localization/app_strings.dart';
import 'package:shwe_tin/features/designs/presentation/cubit/gold_design_cubit.dart';
import 'package:shwe_tin/features/designs/presentation/cubit/gold_design_state.dart';
import 'package:shwe_tin/features/designs/presentation/pages/design_detail_page.dart';
import 'package:shwe_tin/features/designs/presentation/widgets/design_grid.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_calculator_input.dart';
import 'package:shwe_tin/features/shops/presentation/cubit/gold_shop_cubit.dart';
import 'package:shwe_tin/features/shops/presentation/cubit/gold_shop_state.dart';

class SavedDesignsPage extends StatelessWidget {
  const SavedDesignsPage({
    super.key,
    required this.onBrowse,
    this.onOpenCalculator,
  });

  final VoidCallback onBrowse;
  final ValueChanged<GoldCalculatorInput>? onOpenCalculator;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GoldDesignCubit, GoldDesignState>(
      builder: (context, state) {
        final favorites = state.favoriteDesigns;
        final tr = context.tr;

        return AppRefreshIndicator(
          onRefresh: () => _refreshSavedDesigns(context),
          child: ListView(
            physics: kFeedScrollPhysics,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              SectionHeader(
                title: tr.savedDesigns,
                subtitle: favorites.isEmpty
                    ? tr.privateCollection
                    : tr.savedPieces(favorites.length),
              ),
              const SizedBox(height: 18),
              if (favorites.isEmpty)
                EmptyState(
                  icon: Icons.bookmark_border_rounded,
                  title: tr.noSavedDesigns,
                  message: tr.noSavedMessage,
                  action: OutlinedButton.icon(
                    onPressed: onBrowse,
                    icon: const Icon(Icons.diamond_outlined),
                    label: Text(tr.browseShowcase),
                  ),
                )
              else
                BlocBuilder<GoldShopCubit, GoldShopState>(
                  builder: (context, shopState) {
                    return DesignGrid(
                      designs: favorites,
                      heroTagPrefix: 'saved',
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
                              heroTag: 'saved_${design.id}',
                              onOpenCalculator: onOpenCalculator,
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
            ],
          ),
        );
      },
    );
  }
}

/// Re-reads saved pieces and their favourite flags from `gold_designs_box`.
Future<void> _refreshSavedDesigns(BuildContext context) async {
  final cubit = context.read<GoldDesignCubit>();
  await Future<void>.delayed(const Duration(milliseconds: 600));
  await cubit.loadDesigns();
}
