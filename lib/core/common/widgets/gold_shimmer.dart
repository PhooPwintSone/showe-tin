import 'package:flutter/material.dart';

/// Warm metallic palette shared by the shimmer sweep and the skeleton blocks.
abstract final class _ShimmerPalette {
  static const Color darkBase = Color(0xFF1A1A1A);
  static const Color darkMid = Color(0xFF2A2415);
  static const Color darkHighlight = Color(0xFF3D3218);

  static const Color lightBase = Color(0xFFEAE6DF);
  static const Color lightMid = Color(0xFFF1EDE6);
  static const Color lightHighlight = Color(0xFFF7F3EB);
}

/// Animates a diagonal metallic highlight across a skeleton subtree.
///
/// Wrap a group of [ShimmerBox]es so the whole layout shares one sweep:
/// ```dart
/// GoldShimmer(
///   child: Column(children: const [ShimmerBox(height: 14)]),
/// )
/// ```
class GoldShimmer extends StatefulWidget {
  const GoldShimmer({
    super.key,
    required this.child,
    this.period = const Duration(milliseconds: 1250),
  });

  final Widget child;
  final Duration period;

  @override
  State<GoldShimmer> createState() => _GoldShimmerState();
}

class _GoldShimmerState extends State<GoldShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.period)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark
        ? const [
            _ShimmerPalette.darkBase,
            _ShimmerPalette.darkMid,
            _ShimmerPalette.darkHighlight,
            _ShimmerPalette.darkMid,
            _ShimmerPalette.darkBase,
          ]
        : const [
            _ShimmerPalette.lightBase,
            _ShimmerPalette.lightMid,
            _ShimmerPalette.lightHighlight,
            _ShimmerPalette.lightMid,
            _ShimmerPalette.lightBase,
          ];

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final progress = _controller.value * 2 - 1;

        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
              stops: const [0.0, 0.35, 0.5, 0.65, 1.0],
              transform: _SlidingGradientTransform(progress),
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}

/// A single rounded placeholder block. Give it a [width] for fixed bars or
/// leave it null to fill the available horizontal space.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = _defaultRadius,
  });

  static const BorderRadius _defaultRadius = BorderRadius.all(
    Radius.circular(10),
  );

  final double? width;
  final double? height;
  final BorderRadiusGeometry borderRadius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isDark ? _ShimmerPalette.darkBase : _ShimmerPalette.lightBase,
        borderRadius: borderRadius,
      ),
    );
  }
}

/// Slides the shimmer gradient from one side of the bounds to the other.
class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform(this.progress);

  final double progress;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * progress, 0, 0);
  }
}
