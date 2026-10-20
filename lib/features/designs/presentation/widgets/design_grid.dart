import 'package:flutter/material.dart';

import 'package:shwe_tin/features/designs/domain/entities/gold_design.dart';
import 'package:shwe_tin/features/designs/presentation/widgets/design_card.dart';

class DesignGrid extends StatelessWidget {
  const DesignGrid({
    super.key,
    required this.designs,
    required this.shopNameFor,
    required this.onTapDesign,
    required this.onToggleFavorite,
    this.showShopName = true,
    this.heroTagPrefix,
  });

  final List<GoldDesign> designs;
  final String Function(String shopId) shopNameFor;
  final void Function(GoldDesign design) onTapDesign;
  final void Function(GoldDesign design) onToggleFavorite;
  final bool showShopName;

  /// Prefix for the image Hero tag. Must be unique per visible grid because
  /// the tab shell keeps every grid mounted in an IndexedStack.
  final String? heroTagPrefix;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 600
            ? 3
            : 2;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: designs.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisExtent: 326,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (context, index) {
            final design = designs[index];
            return DesignCard(
              design: design,
              shopName: shopNameFor(design.shopId),
              onTap: () => onTapDesign(design),
              onFavorite: () => onToggleFavorite(design),
              showShopName: showShopName,
              heroTag: heroTagPrefix == null
                  ? null
                  : '${heroTagPrefix}_${design.id}',
            );
          },
        );
      },
    );
  }
}
