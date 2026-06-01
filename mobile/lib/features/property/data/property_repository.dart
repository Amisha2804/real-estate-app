import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/dio_client.dart';
import '../domain/property_model.dart';
import 'dummy_data.dart';

class PropertyQuery {
  final String? search;
  final String? category;
  final String? listingType;
  final num? minPrice;
  final num? maxPrice;
  final int? bedrooms;
  final String sort;

  const PropertyQuery({
    this.search,
    this.category,
    this.listingType,
    this.minPrice,
    this.maxPrice,
    this.bedrooms,
    this.sort = 'newest',
  });

  Map<String, dynamic> toParams() => {
        if (search != null && search!.isNotEmpty) 'q': search,
        if (category != null && category != 'all') 'categorySlug': category,
        if (listingType != null) 'listingType': listingType,
        if (minPrice != null) 'minPrice': minPrice,
        if (maxPrice != null) 'maxPrice': maxPrice,
        if (bedrooms != null) 'bedrooms': bedrooms,
        'sort': sort,
      };
}

class PropertyRepository {
  PropertyRepository(this._dio);
  final Dio _dio;

  Future<List<Property>> search(PropertyQuery query) async {
    if (AppConfig.useMockData) return _mockSearch(query);
    final res = await _dio.get('/properties', queryParameters: query.toParams());
    final list = (res.data['data'] as List).cast<Map<String, dynamic>>();
    return list.map(Property.fromJson).toList();
  }

  Future<List<Property>> featured() async {
    if (AppConfig.useMockData) {
      return kDummyProperties.where((p) => p.isFeatured).toList();
    }
    final res = await _dio.get('/properties/featured');
    final list = (res.data['data'] as List).cast<Map<String, dynamic>>();
    return list.map(Property.fromJson).toList();
  }

  Future<Property> getOne(String slugOrId) async {
    if (AppConfig.useMockData) {
      return kDummyProperties.firstWhere(
        (p) => p.slug == slugOrId || p.id == slugOrId,
        orElse: () => kDummyProperties.first,
      );
    }
    final res = await _dio.get('/properties/$slugOrId');
    return Property.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<void> toggleFavorite(String propertyId, bool favorite) async {
    if (AppConfig.useMockData) return;
    if (favorite) {
      await _dio.post('/users/me/favorites/$propertyId');
    } else {
      await _dio.delete('/users/me/favorites/$propertyId');
    }
  }

  List<Property> _mockSearch(PropertyQuery q) {
    var items = [...kDummyProperties];
    if (q.search != null && q.search!.isNotEmpty) {
      final s = q.search!.toLowerCase();
      items = items
          .where((p) =>
              p.title.toLowerCase().contains(s) ||
              p.city.toLowerCase().contains(s) ||
              (p.locality ?? '').toLowerCase().contains(s))
          .toList();
    }
    if (q.category != null && q.category != 'all') {
      final c = q.category!;
      items = items.where((p) {
        final t = p.propertyType.toLowerCase();
        return switch (c) {
          'apartments' => t == 'apartment' || t == 'studio' || t == 'penthouse',
          'villas' => t == 'villa' || t == 'farmhouse',
          'plots' => t == 'plot',
          'commercial' => t == 'shop' || t == 'commercial' || t == 'warehouse',
          'office-spaces' => t == 'office',
          _ => true,
        };
      }).toList();
    }
    if (q.listingType != null) {
      items = items.where((p) => p.listingType == q.listingType).toList();
    }
    if (q.bedrooms != null) {
      items = items.where((p) => (p.bedrooms ?? 0) >= q.bedrooms!).toList();
    }
    switch (q.sort) {
      case 'price_asc':
        items.sort((a, b) => a.price.compareTo(b.price));
      case 'price_desc':
        items.sort((a, b) => b.price.compareTo(a.price));
      case 'popular':
        items.sort((a, b) => b.viewsCount.compareTo(a.viewsCount));
    }
    return items;
  }
}

final propertyRepositoryProvider = Provider<PropertyRepository>(
  (ref) => PropertyRepository(ref.watch(dioProvider)),
);
