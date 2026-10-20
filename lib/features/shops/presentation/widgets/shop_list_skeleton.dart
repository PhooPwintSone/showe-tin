import 'package:flutter/material.dart';

import 'package:shwe_tin/core/common/widgets/gold_shimmer.dart';

/// Vertical directory placeholder matching the Yangon shop cards.
class ShopListSkeleton extends StatelessWidget {
  const ShopListSkeleton({super.key, this.itemCount = 4});

  final int itemCount;

  static const _pill = BorderRadius.all(Radius.circular(999));

  @override
  Widget build(BuildContext context) {
    return GoldShimmer(
      child: Column(
        children: [
          for (var index = 0; index < itemCount; index++)
            Padding(
              padding: EdgeInsets.only(bottom: index == itemCount - 1 ? 0 : 12),
              child: const _ShopCardSkeleton(),
            ),
        ],
      ),
    );
  }
}

class _ShopCardSkeleton extends StatelessWidget {
  const _ShopCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: outline.withValues(alpha: 0.55)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(
            width: 72,
            height: 72,
            borderRadius: BorderRadius.all(Radius.circular(18)),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: ShimmerBox(height: 14)),
                    SizedBox(width: 8),
                    ShimmerBox(
                      width: 20,
                      height: 20,
                      borderRadius: BorderRadius.all(Radius.circular(6)),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                ShimmerBox(
                  width: 74,
                  height: 20,
                  borderRadius: ShopListSkeleton._pill,
                ),
                SizedBox(height: 8),
                ShimmerBox(width: double.infinity, height: 9),
                SizedBox(height: 5),
                ShimmerBox(width: 148, height: 9),
                SizedBox(height: 8),
                Row(
                  children: [
                    ShimmerBox(
                      width: 12,
                      height: 12,
                      borderRadius: BorderRadius.all(Radius.circular(6)),
                    ),
                    SizedBox(width: 5),
                    ShimmerBox(width: 108, height: 8),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
