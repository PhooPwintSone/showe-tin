import 'package:flutter/material.dart';

import 'package:shwe_tin/core/theme/app_pallete.dart';

/// Feed-style scroll physics used by every pull-to-refresh screen.
///
/// [AlwaysScrollableScrollPhysics] keeps the gesture available even when the
/// content is shorter than the viewport; [BouncingScrollPhysics] gives the
/// rubber-band feel of a social feed.
const AlwaysScrollableScrollPhysics kFeedScrollPhysics =
    AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics());

/// Shared Luxury Gold & Onyx styling for pull-to-refresh.
class AppRefreshIndicator extends StatelessWidget {
  const AppRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final RefreshCallback onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppPallete.gold,
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      displacement: 40.0,
      strokeWidth: 2.5,
      child: child,
    );
  }
}
