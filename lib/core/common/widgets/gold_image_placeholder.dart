import 'package:flutter/material.dart';

import 'package:shwe_tin/core/theme/app_pallete.dart';

class GoldImagePlaceholder extends StatelessWidget {
  const GoldImagePlaceholder({
    super.key,
    required this.icon,
    this.label,
    this.height,
    this.width,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
  });

  final IconData icon;
  final String? label;
  final double? height;
  final double? width;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surfaceContainerHighest;

    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppPallete.gold.withValues(alpha: 0.38),
            AppPallete.gold.withValues(alpha: 0.10),
            surface,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -28,
            top: -28,
            child: Container(
              height: 110,
              width: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppPallete.gold.withValues(alpha: 0.22),
                  width: 18,
                ),
              ),
            ),
          ),
          Positioned(
            left: -18,
            bottom: -24,
            child: Container(
              height: 80,
              width: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppPallete.gold.withValues(alpha: 0.08),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 38, color: AppPallete.gold),
                if (label != null && label!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      label!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppPallete.gold,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
