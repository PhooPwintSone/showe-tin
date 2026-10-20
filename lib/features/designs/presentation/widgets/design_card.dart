import 'package:flutter/material.dart';

import 'package:shwe_tin/core/common/widgets/gold_image_placeholder.dart';
import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/core/utils/gold_calculator.dart';
import 'package:shwe_tin/features/designs/domain/entities/gold_design.dart';

class DesignCard extends StatelessWidget {
  const DesignCard({
    super.key,
    required this.design,
    required this.shopName,
    required this.onTap,
    required this.onFavorite,
    this.showShopName = true,
    this.heroTag,
  });

  final GoldDesign design;
  final String shopName;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final bool showShopName;

  /// Unique across simultaneously-built tabs. IndexedStack keeps both the
  /// showcase and saved grids alive, so each grid supplies its own prefix.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (heroTag != null)
                    Hero(tag: heroTag!, child: _placeholder(design))
                  else
                    _placeholder(design),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      color: Colors.black.withValues(alpha: 0.38),
                      shape: const CircleBorder(),
                      child: IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: design.isFavorite
                            ? 'Remove from saved'
                            : 'Save design',
                        onPressed: onFavorite,
                        icon: Icon(
                          design.isFavorite
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: design.isFavorite
                              ? AppPallete.gold
                              : Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    design.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${design.category} · ${design.goldQuality}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: AppPallete.gold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    GoldCalculator.weightLabel(design),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: textTheme.bodySmall?.color?.withValues(
                        alpha: 0.62,
                      ),
                    ),
                  ),
                  if (showShopName) ...[
                    const SizedBox(height: 3),
                    Text(
                      shopName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(
                        color: textTheme.bodySmall?.color?.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(GoldDesign design) {
    return GoldImagePlaceholder(
      icon: _categoryIcon(design.category),
      label: design.category.toUpperCase(),
      borderRadius: BorderRadius.zero,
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
