import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox({this.width, this.height, this.radius = 12});
  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: dark ? const Color(0xFF222C30) : const Color(0xFFEDF1F3),
      highlightColor: dark ? const Color(0xFF2C383D) : const Color(0xFFF7FAFB),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

/// Skeleton for a vertical property card.
class PropertyCardSkeleton extends StatelessWidget {
  const PropertyCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          _ShimmerBox(height: 160, radius: 16),
          SizedBox(height: 14),
          _ShimmerBox(height: 16, width: 180),
          SizedBox(height: 10),
          _ShimmerBox(height: 12, width: 120),
          SizedBox(height: 14),
          _ShimmerBox(height: 14, width: 100),
        ],
      ),
    );
  }
}

class PropertyListSkeleton extends StatelessWidget {
  const PropertyListSkeleton({super.key, this.count = 4});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        count,
        (_) => const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: PropertyCardSkeleton(),
        ),
      ),
    );
  }
}
