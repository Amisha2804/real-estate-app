class AgentInfo {
  final String id;
  final String fullName;
  final String? avatarUrl;
  final String? phone;
  final String? agencyName;
  final bool isVerified;
  final double rating;

  const AgentInfo({
    required this.id,
    required this.fullName,
    this.avatarUrl,
    this.phone,
    this.agencyName,
    this.isVerified = false,
    this.rating = 0,
  });

  factory AgentInfo.fromJson(Map<String, dynamic> json) {
    final profile = json['agentProfile'] as Map<String, dynamic>?;
    return AgentInfo(
      id: json['id'] as String,
      fullName: (json['fullName'] ?? 'Agent') as String,
      avatarUrl: json['avatarUrl'] as String?,
      phone: json['phone'] as String?,
      agencyName: profile?['agencyName'] as String?,
      isVerified: (profile?['isVerified'] ?? false) as bool,
      rating: ((profile?['ratingAvg'] ?? 0) as num).toDouble(),
    );
  }
}

class Property {
  final String id;
  final String slug;
  final String title;
  final String description;
  final String listingType; // SALE | RENT
  final String propertyType;
  final num price;
  final String currency;
  final double areaSqft;
  final int? bedrooms;
  final int? bathrooms;
  final int? balconies;
  final String city;
  final String? locality;
  final String state;
  final double? latitude;
  final double? longitude;
  final List<String> images;
  final List<String> amenities;
  final String? furnishing;
  final bool isFeatured;
  final bool isFavorited;
  final int viewsCount;
  final AgentInfo? agent;

  const Property({
    required this.id,
    required this.slug,
    required this.title,
    required this.description,
    required this.listingType,
    required this.propertyType,
    required this.price,
    required this.areaSqft,
    required this.city,
    required this.state,
    this.currency = '₹',
    this.bedrooms,
    this.bathrooms,
    this.balconies,
    this.locality,
    this.latitude,
    this.longitude,
    this.images = const [],
    this.amenities = const [],
    this.furnishing,
    this.isFeatured = false,
    this.isFavorited = false,
    this.viewsCount = 0,
    this.agent,
  });

  bool get isRent => listingType == 'RENT';
  String get typeLabel => propertyType
      .split('_')
      .map((w) => w.isEmpty ? w : '${w[0]}${w.substring(1).toLowerCase()}')
      .join(' ');
  String get primaryImage => images.isNotEmpty ? images.first : '';
  String get locationLabel => [locality, city].where((e) => e != null && e!.isNotEmpty).join(', ');

  Property copyWith({bool? isFavorited}) => Property(
        id: id,
        slug: slug,
        title: title,
        description: description,
        listingType: listingType,
        propertyType: propertyType,
        price: price,
        currency: currency,
        areaSqft: areaSqft,
        bedrooms: bedrooms,
        bathrooms: bathrooms,
        balconies: balconies,
        city: city,
        locality: locality,
        state: state,
        latitude: latitude,
        longitude: longitude,
        images: images,
        amenities: amenities,
        furnishing: furnishing,
        isFeatured: isFeatured,
        isFavorited: isFavorited ?? this.isFavorited,
        viewsCount: viewsCount,
        agent: agent,
      );

  factory Property.fromJson(Map<String, dynamic> json) {
    final imgs = (json['images'] as List?)
            ?.map((e) => (e as Map<String, dynamic>)['url'] as String)
            .toList() ??
        const <String>[];
    return Property(
      id: json['id'] as String,
      slug: (json['slug'] ?? json['id']) as String,
      title: (json['title'] ?? '') as String,
      description: (json['description'] ?? '') as String,
      listingType: (json['listingType'] ?? 'SALE') as String,
      propertyType: (json['propertyType'] ?? 'APARTMENT') as String,
      price: (json['price'] is String)
          ? num.tryParse(json['price'] as String) ?? 0
          : (json['price'] ?? 0) as num,
      currency: _currencySymbol((json['currency'] ?? 'INR') as String),
      areaSqft: ((json['areaSqft'] ?? 0) as num).toDouble(),
      bedrooms: json['bedrooms'] as int?,
      bathrooms: json['bathrooms'] as int?,
      balconies: json['balconies'] as int?,
      city: (json['city'] ?? '') as String,
      locality: json['locality'] as String?,
      state: (json['state'] ?? '') as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      images: imgs,
      amenities: (json['amenities'] as List?)?.map((e) => e as String).toList() ?? const [],
      furnishing: json['furnishing'] as String?,
      isFeatured: (json['isFeatured'] ?? false) as bool,
      isFavorited: (json['isFavorited'] ?? false) as bool,
      viewsCount: (json['viewsCount'] ?? 0) as int,
      agent: json['agent'] is Map<String, dynamic>
          ? AgentInfo.fromJson(json['agent'] as Map<String, dynamic>)
          : null,
    );
  }

  static String _currencySymbol(String code) => switch (code) {
        'INR' => '₹',
        'USD' => '\$',
        'EUR' => '€',
        _ => '₹',
      };
}
