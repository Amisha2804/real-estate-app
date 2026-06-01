class LeadModel {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? message;
  final String status;
  final String? propertyTitle;
  final DateTime createdAt;

  const LeadModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.status,
    required this.createdAt,
    this.email,
    this.message,
    this.propertyTitle,
  });

  factory LeadModel.fromJson(Map<String, dynamic> j) => LeadModel(
        id: j['id'] as String,
        name: (j['name'] ?? '') as String,
        phone: (j['phone'] ?? '') as String,
        email: j['email'] as String?,
        message: j['message'] as String?,
        status: (j['status'] ?? 'NEW') as String,
        propertyTitle: (j['property'] as Map<String, dynamic>?)?['title'] as String?,
        createdAt: DateTime.tryParse((j['createdAt'] ?? '') as String) ?? DateTime.now(),
      );
}

class TopProperty {
  final String id;
  final String slug;
  final String title;
  final int views;
  final int favorites;
  final int leads;
  final String status;

  const TopProperty({
    required this.id,
    required this.slug,
    required this.title,
    required this.views,
    required this.favorites,
    required this.leads,
    required this.status,
  });

  factory TopProperty.fromJson(Map<String, dynamic> j) => TopProperty(
        id: j['id'] as String,
        slug: (j['slug'] ?? '') as String,
        title: (j['title'] ?? '') as String,
        views: (j['viewsCount'] ?? 0) as int,
        favorites: ((j['_count'] as Map?)?['favorites'] ?? 0) as int,
        leads: ((j['_count'] as Map?)?['leads'] ?? 0) as int,
        status: (j['status'] ?? 'APPROVED') as String,
      );
}

class AgentAnalytics {
  final int totalListings;
  final int activeListings;
  final int pendingListings;
  final int soldListings;
  final int totalViews;
  final int totalFavorites;
  final int totalVisits;
  final int totalLeads;
  final int newLeads;
  final int convertedLeads;
  final String? subscriptionPlan;
  final List<TopProperty> topProperties;
  final List<LeadModel> recentLeads;

  const AgentAnalytics({
    required this.totalListings,
    required this.activeListings,
    required this.pendingListings,
    required this.soldListings,
    required this.totalViews,
    required this.totalFavorites,
    required this.totalVisits,
    required this.totalLeads,
    required this.newLeads,
    required this.convertedLeads,
    this.subscriptionPlan,
    this.topProperties = const [],
    this.recentLeads = const [],
  });

  factory AgentAnalytics.fromJson(Map<String, dynamic> j) {
    final listings = (j['listings'] ?? {}) as Map<String, dynamic>;
    final engagement = (j['engagement'] ?? {}) as Map<String, dynamic>;
    final leads = (j['leads'] ?? {}) as Map<String, dynamic>;
    final sub = j['subscription'] as Map<String, dynamic>?;
    return AgentAnalytics(
      totalListings: (listings['total'] ?? 0) as int,
      activeListings: (listings['active'] ?? 0) as int,
      pendingListings: (listings['pending'] ?? 0) as int,
      soldListings: (listings['sold'] ?? 0) as int,
      totalViews: (engagement['totalViews'] ?? 0) as int,
      totalFavorites: (engagement['totalFavorites'] ?? 0) as int,
      totalVisits: (engagement['totalVisits'] ?? 0) as int,
      totalLeads: (leads['total'] ?? 0) as int,
      newLeads: (leads['new'] ?? 0) as int,
      convertedLeads: (leads['converted'] ?? 0) as int,
      subscriptionPlan: sub?['plan'] as String?,
      topProperties: (j['topProperties'] as List?)
              ?.map((e) => TopProperty.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      recentLeads: (j['recentLeads'] as List?)
              ?.map((e) => LeadModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}

class SubscriptionPlanModel {
  final String id;
  final String name;
  final int priceCents;
  final String currency;
  final String interval; // MONTH | YEAR
  final int listingLimit;
  final List<String> features;

  const SubscriptionPlanModel({
    required this.id,
    required this.name,
    required this.priceCents,
    required this.currency,
    required this.interval,
    required this.listingLimit,
    required this.features,
  });

  double get price => priceCents / 100;

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> j) => SubscriptionPlanModel(
        id: j['id'] as String,
        name: (j['name'] ?? '') as String,
        priceCents: (j['priceCents'] ?? 0) as int,
        currency: (j['currency'] ?? 'INR') as String,
        interval: (j['interval'] ?? 'MONTH') as String,
        listingLimit: (j['listingLimit'] ?? 0) as int,
        features: (j['features'] as List?)?.map((e) => e as String).toList() ?? const [],
      );
}
