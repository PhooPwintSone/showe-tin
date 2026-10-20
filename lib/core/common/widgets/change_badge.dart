import 'package:flutter/material.dart';

import 'package:shwe_tin/core/theme/app_pallete.dart';
import 'package:shwe_tin/core/utils/app_formatters.dart';

class ChangeBadge extends StatelessWidget {
  const ChangeBadge({
    super.key,
    required this.change,
    required this.percent,
    required this.currency,
    this.compact = false,
  });

  final double? change;
  final double? percent;
  final String currency;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final value = change;
    final percentValue = percent;
    if (value == null || percentValue == null) {
      return const SizedBox.shrink();
    }

    final isUp = value > 0;
    final isFlat = value == 0;
    final color = isFlat
        ? AppPallete.muted
        : isUp
        ? AppPallete.positive
        : AppPallete.negative;
    final icon = isFlat
        ? Icons.trending_flat_rounded
        : isUp
        ? Icons.trending_up_rounded
        : Icons.trending_down_rounded;
    final text = compact
        ? AppFormatters.signedPercent(percentValue)
        : '${AppFormatters.signedPrice(value, currency)} '
              '(${AppFormatters.signedPercent(percentValue)})';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
