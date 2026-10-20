import 'package:flutter/material.dart';

import 'package:shwe_tin/core/common/widgets/gold_shimmer.dart';

/// Two-column showcase placeholder matching `DesignGrid`'s card footprint.
class DesignGridSkeleton extends StatelessWidget {
  const DesignGridSkeleton({super.key, this.itemCount = 6});

  final int itemCount;

  static const _pill = BorderRadius.all(Radius.circular(999));

  @override
  Widget build(BuildContext context) {
    return GoldShimmer(
      child: LayoutBuilder(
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
            itemCount: itemCount,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisExtent: 326,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) => const _DesignCardSkeleton(),
          );
        },
      ),
    );
  }
}

class _DesignCardSkeleton extends StatelessWidget {
  const _DesignCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: outline.withValues(alpha: 0.55)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ShimmerBox(
              width: double.infinity,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(12, 12, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: double.infinity, height: 12),
                SizedBox(height: 6),
                ShimmerBox(width: 102, height: 9),
                SizedBox(height: 10),
                ShimmerBox(
                  width: 92,
                  height: 22,
                  borderRadius: DesignGridSkeleton._pill,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
