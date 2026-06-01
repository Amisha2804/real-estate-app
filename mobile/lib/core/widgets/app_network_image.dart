import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Cached network image with a shimmer placeholder and graceful error fallback.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.radius = 0,
  });

  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final image = url.isEmpty
        ? _fallback(scheme)
        : CachedNetworkImage(
            imageUrl: url,
            fit: fit,
            width: width,
            height: height,
            placeholder: (_, __) => _shimmer(context),
            errorWidget: (_, __, ___) => _fallback(scheme),
          );
    return radius > 0
        ? ClipRRect(borderRadius: BorderRadius.circular(radius), child: image)
        : image;
  }

  Widget _shimmer(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: dark ? const Color(0xFF222C30) : const Color(0xFFEDF1F3),
      highlightColor: dark ? const Color(0xFF2C383D) : const Color(0xFFF7FAFB),
      child: Container(width: width, height: height, color: Colors.white),
    );
  }

  Widget _fallback(ColorScheme scheme) => Container(
        width: width,
        height: height,
        color: scheme.onSurface.withOpacity(.06),
        child: Icon(Icons.image_outlined, color: scheme.onSurface.withOpacity(.3)),
      );
}
