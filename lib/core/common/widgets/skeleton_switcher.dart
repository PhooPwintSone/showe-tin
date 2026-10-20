import 'dart:async';

import 'package:flutter/material.dart';

/// Fades between a skeleton and real content while guaranteeing the skeleton
/// stays visible for [minimumSkeletonDuration].
///
/// The minimum window starts when [loading] flips to `true`, so a fast Hive
/// read does not cause a one-frame skeleton flash.
class SkeletonSwitcher extends StatefulWidget {
  const SkeletonSwitcher({
    super.key,
    required this.loading,
    required this.skeleton,
    required this.child,
    this.duration = const Duration(milliseconds: 250),
    this.minimumSkeletonDuration = const Duration(milliseconds: 700),
  });

  final bool loading;
  final Widget skeleton;
  final Widget child;
  final Duration duration;
  final Duration minimumSkeletonDuration;

  @override
  State<SkeletonSwitcher> createState() => _SkeletonSwitcherState();
}

class _SkeletonSwitcherState extends State<SkeletonSwitcher> {
  late bool _showSkeleton;
  bool _minimumElapsed = true;
  Timer? _minimumTimer;

  @override
  void initState() {
    super.initState();
    _showSkeleton = widget.loading;
    if (widget.loading) {
      _startMinimumWindow();
    }
  }

  @override
  void didUpdateWidget(covariant SkeletonSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.loading && !oldWidget.loading) {
      _startMinimumWindow();
      _showSkeleton = true;
    } else if (!widget.loading && oldWidget.loading && _minimumElapsed) {
      _showSkeleton = false;
    }
  }

  void _startMinimumWindow() {
    _minimumTimer?.cancel();
    _minimumElapsed = false;
    _minimumTimer = Timer(widget.minimumSkeletonDuration, () {
      _minimumElapsed = true;
      if (!widget.loading && mounted) {
        setState(() => _showSkeleton = false);
      }
    });
  }

  @override
  void dispose() {
    _minimumTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: _showSkeleton,
      child: AnimatedSwitcher(
        duration: widget.duration,
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: _showSkeleton
            ? KeyedSubtree(
                key: const ValueKey('skeleton'),
                child: widget.skeleton,
              )
            : KeyedSubtree(key: const ValueKey('content'), child: widget.child),
      ),
    );
  }
}
