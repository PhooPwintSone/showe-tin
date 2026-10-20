import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shwe_tin/core/common/widgets/empty_state.dart';
import 'package:shwe_tin/core/common/widgets/section_header.dart';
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

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            SectionHeader(
              title: 'Saved Designs',
              subtitle: favorites.isEmpty
                  ? 'Your private collection lives here'
                  : '${favorites.length} saved ${favorites.length == 1 ? 'piece' : 'pieces'}',
            ),
            const SizedBox(height: 18),
            if (favorites.isEmpty)
              EmptyState(
                icon: Icons.bookmark_border_rounded,
                title: 'No saved designs yet',
                message:
                    'Tap the bookmark on any design to keep it here. Saved '
                    'pieces persist offline in Hive.',
                action: OutlinedButton.icon(
                  onPressed: onBrowse,
                  icon: const Icon(Icons.diamond_outlined),
                  label: const Text('Browse the showcase'),
                ),
              )
            else
              BlocBuilder<GoldShopCubit, GoldShopState>(
                builder: (context, shopState) {
                  return DesignGrid(
                    designs: favorites,
                    heroTagPrefix: 'saved',
                    shopNameFor: (shopId) =>
                        shopState.shopById(shopId)?.name ?? 'Yangon Gold Shop',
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
