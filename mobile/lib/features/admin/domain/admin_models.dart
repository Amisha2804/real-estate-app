class AdminDashboard {
  final int users;
  final int agents;
  final int verifiedAgents;
  final int properties;
  final int pendingApprovals;
  final int leads;
  final int visits;
  final int activeSubscriptions;
  final int newUsers30;
  final int newProperties30;
  final Map<String, int> propertiesByStatus;

  const AdminDashboard({
    required this.users,
    required this.agents,
    required this.verifiedAgents,
    required this.properties,
    required this.pendingApprovals,
    required this.leads,
    required this.visits,
    required this.activeSubscriptions,
    required this.newUsers30,
    required this.newProperties30,
    required this.propertiesByStatus,
  });

  factory AdminDashboard.fromJson(Map<String, dynamic> j) {
    final t = (j['totals'] ?? {}) as Map<String, dynamic>;
    final last = (j['last30Days'] ?? {}) as Map<String, dynamic>;
    final byStatus = (j['propertiesByStatus'] ?? {}) as Map<String, dynamic>;
    return AdminDashboard(
      users: (t['users'] ?? 0) as int,
      agents: (t['agents'] ?? 0) as int,
      verifiedAgents: (t['verifiedAgents'] ?? 0) as int,
      properties: (t['properties'] ?? 0) as int,
      pendingApprovals: (t['pendingApprovals'] ?? 0) as int,
      leads: (t['leads'] ?? 0) as int,
      visits: (t['visits'] ?? 0) as int,
      activeSubscriptions: (t['activeSubscriptions'] ?? 0) as int,
      newUsers30: (last['newUsers'] ?? 0) as int,
      newProperties30: (last['newProperties'] ?? 0) as int,
      propertiesByStatus: byStatus.map((k, v) => MapEntry(k, (v ?? 0) as int)),
    );
  }
}

class AdminUser {
  final String id;
  final String fullName;
  final String? email;
  final String phone;
  final String role;
  final bool isActive;
  final String? avatarUrl;
  final int propertiesCount;

  const AdminUser({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.role,
    required this.isActive,
    this.email,
    this.avatarUrl,
    this.propertiesCount = 0,
  });

  factory AdminUser.fromJson(Map<String, dynamic> j) => AdminUser(
        id: j['id'] as String,
        fullName: (j['fullName'] ?? '') as String,
        email: j['email'] as String?,
        phone: (j['phone'] ?? '') as String,
        role: (j['role'] ?? 'USER') as String,
        isActive: (j['isActive'] ?? true) as bool,
        avatarUrl: j['avatarUrl'] as String?,
        propertiesCount: ((j['_count'] as Map?)?['properties'] ?? 0) as int,
      );
}

class AdminReports {
  final List<({String city, int listings})> topCities;
  final List<({String name, int listings, int views})> topAgents;
  final List<({String status, int count})> leadsByStatus;
  final List<({String type, int count})> listingsByType;
  final double conversionRate;

  const AdminReports({
    required this.topCities,
    required this.topAgents,
    required this.leadsByStatus,
    required this.listingsByType,
    required this.conversionRate,
  });

  factory AdminReports.fromJson(Map<String, dynamic> j) => AdminReports(
        topCities: (j['topCities'] as List? ?? [])
            .map((e) => (city: (e['city'] ?? '') as String, listings: (e['listings'] ?? 0) as int))
            .toList(),
        topAgents: (j['topAgents'] as List? ?? [])
            .map((e) => (
                  name: (e['name'] ?? '') as String,
                  listings: (e['listings'] ?? 0) as int,
                  views: (e['totalViews'] ?? 0) as int
                ))
            .toList(),
        leadsByStatus: (j['leadsByStatus'] as List? ?? [])
            .map((e) => (status: (e['status'] ?? '') as String, count: (e['count'] ?? 0) as int))
            .toList(),
        listingsByType: (j['listingsByType'] as List? ?? [])
            .map((e) => (type: (e['type'] ?? '') as String, count: (e['count'] ?? 0) as int))
            .toList(),
        conversionRate: ((j['conversionRate'] ?? 0) as num).toDouble(),
      );
}

class BannerModel {
  final String id;
  final String title;
  final String imageUrl;
  final String position;
  final bool isActive;

  const BannerModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.position,
    required this.isActive,
  });

  factory BannerModel.fromJson(Map<String, dynamic> j) => BannerModel(
        id: j['id'] as String,
        title: (j['title'] ?? '') as String,
        imageUrl: (j['imageUrl'] ?? '') as String,
        position: (j['position'] ?? 'HOME_TOP') as String,
        isActive: (j['isActive'] ?? true) as bool,
      );
}
