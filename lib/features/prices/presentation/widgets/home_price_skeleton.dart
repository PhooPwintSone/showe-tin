import 'package:flutter/material.dart';

import 'package:shwe_tin/core/common/widgets/gold_shimmer.dart';
import 'package:shwe_tin/core/theme/app_pallete.dart';

/// Home dashboard placeholder: market strip, Global/16/15 Pe Yay cards, the
/// 7-day chart and the three featured design minis.
class HomePriceSkeleton extends StatelessWidget {
  const HomePriceSkeleton({super.key});

  static const _pill = BorderRadius.all(Radius.circular(999));

  @override
  Widget build(BuildContext context) {
    return const GoldShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _MarketStripSkeleton(),
          SizedBox(height: 18),
          _PriceCardSkeleton(),
          SizedBox(height: 24),
          _SectionHeaderSkeleton(),
          SizedBox(height: 12),
          _PriceCardSkeleton(highlighted: true),
          SizedBox(height: 12),
          _PriceCardSkeleton(),
          SizedBox(height: 14),
          ShimmerBox(height: 44, width: double.infinity, borderRadius: _pill),
          SizedBox(height: 22),
          _ChartSkeleton(),
          SizedBox(height: 26),
          _FeaturedHeaderSkeleton(),
          SizedBox(height: 12),
          _FeaturedCarouselSkeleton(),
          SizedBox(height: 22),
          _DisclaimerSkeleton(),
        ],
      ),
    );
  }
}

class _MarketStripSkeleton extends StatelessWidget {
  const _MarketStripSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerBox(width: 108, height: 10),
              SizedBox(height: 8),
              Row(
                children: [
                  ShimmerBox(
                    width: 12,
                    height: 12,
                    borderRadius: BorderRadius.all(Radius.circular(6)),
                  ),
                  SizedBox(width: 6),
                  ShimmerBox(width: 156, height: 8),
                ],
              ),
            ],
          ),
        ),
        SizedBox(width: 12),
        ShimmerBox(
          width: 38,
          height: 38,
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ],
    );
  }
}

class _PriceCardSkeleton extends StatelessWidget {
  const _PriceCardSkeleton({this.highlighted = false});

  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: highlighted
              ? AppPallete.gold.withValues(alpha: 0.45)
              : outline.withValues(alpha: 0.55),
          width: highlighted ? 1.4 : 1,
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ShimmerBox(
                width: 42,
                height: 42,
                borderRadius: BorderRadius.all(Radius.circular(13)),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FractionallySizedBox(
                      widthFactor: 0.72,
                      child: ShimmerBox(height: 14),
                    ),
                    SizedBox(height: 6),
                    FractionallySizedBox(
                      widthFactor: 0.9,
                      child: ShimmerBox(height: 9),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 10),
              ShimmerBox(
                width: 68,
                height: 24,
                borderRadius: HomePriceSkeleton._pill,
              ),
            ],
          ),
          SizedBox(height: 16),
          ShimmerBox(
            width: double.infinity,
            height: 1,
            borderRadius: BorderRadius.zero,
          ),
          SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _RateSkeleton()),
              SizedBox(width: 16),
              Expanded(child: _RateSkeleton()),
            ],
          ),
          SizedBox(height: 14),
          Row(
            children: [
              ShimmerBox(
                width: 13,
                height: 13,
                borderRadius: BorderRadius.all(Radius.circular(7)),
              ),
              SizedBox(width: 6),
              Expanded(child: ShimmerBox(height: 8)),
            ],
          ),
        ],
      ),
    );
  }
}

class _RateSkeleton extends StatelessWidget {
  const _RateSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerBox(width: 36, height: 8),
        SizedBox(height: 6),
        ShimmerBox(width: double.infinity, height: 22),
        SizedBox(height: 8),
        ShimmerBox(
          width: 74,
          height: 18,
          borderRadius: HomePriceSkeleton._pill,
        ),
      ],
    );
  }
}

class _SectionHeaderSkeleton extends StatelessWidget {
  const _SectionHeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerBox(width: 136, height: 14),
              SizedBox(height: 6),
              ShimmerBox(width: 196, height: 8),
            ],
          ),
        ),
        SizedBox(width: 12),
        ShimmerBox(
          width: 48,
          height: 20,
          borderRadius: HomePriceSkeleton._pill,
        ),
      ],
    );
  }
}

class _ChartSkeleton extends StatelessWidget {
  const _ChartSkeleton();

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;

    return Container(
      height: 220,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: outline.withValues(alpha: 0.55)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(width: 132, height: 14),
                    SizedBox(height: 6),
                    ShimmerBox(width: 158, height: 8),
                  ],
                ),
              ),
              SizedBox(width: 10),
              ShimmerBox(
                width: 68,
                height: 24,
                borderRadius: HomePriceSkeleton._pill,
              ),
            ],
          ),
          SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ShimmerBox(
                  height: 28,
                  borderRadius: HomePriceSkeleton._pill,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: ShimmerBox(
                  height: 28,
                  borderRadius: HomePriceSkeleton._pill,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: ShimmerBox(
                  height: 28,
                  borderRadius: HomePriceSkeleton._pill,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Expanded(
            child: ShimmerBox(
              width: double.infinity,
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedHeaderSkeleton extends StatelessWidget {
  const _FeaturedHeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerBox(width: 164, height: 14),
              SizedBox(height: 6),
              ShimmerBox(width: 204, height: 8),
            ],
          ),
        ),
        SizedBox(width: 12),
        ShimmerBox(
          width: 62,
          height: 20,
          borderRadius: HomePriceSkeleton._pill,
        ),
      ],
    );
  }
}

class _FeaturedCarouselSkeleton extends StatelessWidget {
  const _FeaturedCarouselSkeleton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 214,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Row(
          children: [
            for (var index = 0; index < 3; index++) ...[
              if (index > 0) const SizedBox(width: 12),
              const _FeaturedCardSkeleton(),
            ],
          ],
        ),
      ),
    );
  }
}

class _FeaturedCardSkeleton extends StatelessWidget {
  const _FeaturedCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;

    return Container(
      width: 168,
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
            padding: EdgeInsets.fromLTRB(11, 10, 11, 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 118, height: 12),
                SizedBox(height: 6),
                ShimmerBox(width: 88, height: 9),
                SizedBox(height: 6),
                ShimmerBox(width: 72, height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DisclaimerSkeleton extends StatelessWidget {
  const _DisclaimerSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FractionallySizedBox(
          widthFactor: 0.82,
          alignment: Alignment.center,
          child: ShimmerBox(height: 8),
        ),
        SizedBox(height: 6),
        FractionallySizedBox(
          widthFactor: 0.64,
          alignment: Alignment.center,
          child: ShimmerBox(height: 8),
        ),
      ],
    );
  }
}
