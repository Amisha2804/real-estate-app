import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/property/application/property_providers.dart';
import '../../features/property/domain/property_model.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import 'app_network_image.dart';

/// A rounded, premium property card. [horizontal] renders a wide layout for lists;
/// otherwise a stacked card suited to carousels/grids.
class PropertyCard extends ConsumerWidget {
  const PropertyCard({
    super.key,
    required this.property,
    this.onTap,
    this.width,
    this.compact = false,
  });

  final Property property;
  final VoidCallback? onTap;
  final double? width;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isFav = ref.watch(favoritesProvider).contains(property.id);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(theme.brightness == Brightness.dark ? .25 : .05),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _imageHeader(context, ref, isFav),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.isRent
                        ? Formatters.rent(property.price, currency: property.currency)
                        : Formatters.price(property.price, currency: property.currency),
                    style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.primary),
                  ),
                  const SizedBox(height: 6),
                  Text(property.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 15, color: AppColors.textTertiary),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(property.locationLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium),
                      ),
                    ],
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 12),
                    _specsRow(theme),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageHeader(BuildContext context, WidgetRef ref, bool isFav) {
    return Stack(
      children: [
        AspectRatio(
          aspectRatio: compact ? 16 / 10 : 16 / 11,
          child: AppNetworkImage(url: property.primaryImage, width: double.infinity),
        ),
        Positioned(
          top: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: property.isRent ? AppColors.info : AppColors.primary,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              property.isRent ? 'For Rent' : 'For Sale',
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        if (property.isFeatured)
          Positioned(
            top: 12,
            left: property.isRent ? 92 : 92,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, size: 13, color: Colors.white),
                  SizedBox(width: 3),
                  Text('Featured',
                      style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        Positioned(
          top: 8,
          right: 8,
          child: Material(
            color: Colors.white.withOpacity(.92),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => ref.read(favoritesProvider.notifier).toggle(property.id),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  size: 20,
                  color: isFav ? AppColors.error : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _specsRow(ThemeData theme) {
    final specs = <Widget>[
      if (property.bedrooms != null) _spec(Icons.bed_outlined, '${property.bedrooms} Beds'),
      if (property.bathrooms != null) _spec(Icons.bathtub_outlined, '${property.bathrooms} Baths'),
      _spec(Icons.square_foot_outlined, Formatters.area(property.areaSqft)),
    ];
    return Row(
      children: [
        for (var i = 0; i < specs.length; i++) ...[
          if (i > 0)
            Container(
              height: 14,
              width: 1,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              color: theme.dividerColor,
            ),
          Flexible(child: specs[i]),
        ],
      ],
    );
  }

  Widget _spec(IconData icon, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 5),
          Flexible(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          ),
        ],
      );
}
