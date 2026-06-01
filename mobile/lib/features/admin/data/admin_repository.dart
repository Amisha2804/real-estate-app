import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/dio_client.dart';
import '../../property/domain/property_model.dart';
import '../../property/data/dummy_data.dart';
import '../domain/admin_models.dart';

class AdminRepository {
  AdminRepository(this._dio);
  final Dio _dio;

  Future<AdminDashboard> dashboard() async {
    if (AppConfig.useMockData) return _mockDashboard();
    final res = await _dio.get('/admin/dashboard');
    return AdminDashboard.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<AdminReports> reports() async {
    if (AppConfig.useMockData) return _mockReports();
    final res = await _dio.get('/admin/reports');
    return AdminReports.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<List<AdminUser>> users({String? role, String? q}) async {
    if (AppConfig.useMockData) {
      var list = _mockUsers();
      if (role != null) list = list.where((u) => u.role == role).toList();
      if (q != null && q.isNotEmpty) {
        final s = q.toLowerCase();
        list = list.where((u) => u.fullName.toLowerCase().contains(s) || (u.email ?? '').toLowerCase().contains(s)).toList();
      }
      return list;
    }
    final res = await _dio.get('/admin/users', queryParameters: {
      if (role != null) 'role': role,
      if (q != null && q.isNotEmpty) 'q': q,
    });
    return (res.data['data'] as List).map((e) => AdminUser.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> updateUser(String id, {bool? isActive, String? role}) async {
    if (AppConfig.useMockData) return;
    await _dio.patch('/admin/users/$id', data: {
      if (isActive != null) 'isActive': isActive,
      if (role != null) 'role': role,
    });
  }

  Future<List<AdminUser>> agents({bool? verified}) async {
    if (AppConfig.useMockData) {
      return _mockUsers().where((u) => u.role == 'AGENT').toList();
    }
    final res = await _dio.get('/admin/agents', queryParameters: {
      if (verified != null) 'verified': verified,
    });
    return (res.data['data'] as List).map((e) => AdminUser.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> verifyAgent(String id, bool isVerified) async {
    if (AppConfig.useMockData) return;
    await _dio.patch('/admin/agents/$id/verify', data: {'isVerified': isVerified});
  }

  Future<List<Property>> properties({String status = 'PENDING'}) async {
    if (AppConfig.useMockData) {
      // Pretend a couple of listings are awaiting approval.
      return kDummyProperties.take(3).toList();
    }
    final res = await _dio.get('/admin/properties', queryParameters: {'status': status});
    return (res.data['data'] as List).map((e) => Property.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> moderateProperty(String id, String status, {String? reason}) async {
    if (AppConfig.useMockData) return;
    await _dio.patch('/admin/properties/$id/moderate', data: {
      'status': status,
      if (reason != null) 'rejectionReason': reason,
    });
  }

  Future<List<BannerModel>> banners() async {
    if (AppConfig.useMockData) return _mockBanners();
    final res = await _dio.get('/banners/all');
    return (res.data['data'] as List).map((e) => BannerModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> createBanner({
    required String title,
    required String imageUrl,
    String position = 'HOME_TOP',
  }) async {
    if (AppConfig.useMockData) return;
    await _dio.post('/banners', data: {'title': title, 'imageUrl': imageUrl, 'position': position});
  }

  Future<void> toggleBanner(String id, bool isActive) async {
    if (AppConfig.useMockData) return;
    await _dio.patch('/banners/$id', data: {'isActive': isActive});
  }

  Future<void> broadcast({required String title, required String body, String? role}) async {
    if (AppConfig.useMockData) return;
    await _dio.post('/admin/broadcast', data: {
      'title': title,
      'body': body,
      if (role != null) 'role': role,
    });
  }

  // ───────────── Mock builders ─────────────

  AdminDashboard _mockDashboard() => const AdminDashboard(
        users: 1280,
        agents: 86,
        verifiedAgents: 54,
        properties: 642,
        pendingApprovals: 12,
        leads: 318,
        visits: 154,
        activeSubscriptions: 39,
        newUsers30: 214,
        newProperties30: 73,
        propertiesByStatus: {
          'APPROVED': 540,
          'PENDING': 12,
          'REJECTED': 18,
          'SOLD': 60,
          'RENTED': 12,
        },
      );

  AdminReports _mockReports() => const AdminReports(
        topCities: [
          (city: 'Bengaluru', listings: 184),
          (city: 'Mumbai', listings: 152),
          (city: 'Pune', listings: 121),
          (city: 'Hyderabad', listings: 98),
          (city: 'Chennai', listings: 64),
        ],
        topAgents: [
          (name: 'Aarav Mehta', listings: 42, views: 12840),
          (name: 'Diya Sharma', listings: 38, views: 11020),
          (name: 'Kabir Nair', listings: 27, views: 7430),
        ],
        leadsByStatus: [
          (status: 'NEW', count: 120),
          (status: 'CONTACTED', count: 88),
          (status: 'IN_PROGRESS', count: 54),
          (status: 'CONVERTED', count: 41),
          (status: 'LOST', count: 15),
        ],
        listingsByType: [
          (type: 'APARTMENT', count: 312),
          (type: 'VILLA', count: 96),
          (type: 'PLOT', count: 74),
          (type: 'COMMERCIAL', count: 58),
        ],
        conversionRate: 12.9,
      );

  List<AdminUser> _mockUsers() => [
        const AdminUser(id: 'agent-1', fullName: 'Aarav Mehta', email: 'agent1@estatehub.app', phone: '+919100000001', role: 'AGENT', isActive: true, avatarUrl: 'https://picsum.photos/seed/agent-0/200/200', propertiesCount: 42),
        const AdminUser(id: 'agent-2', fullName: 'Diya Sharma', email: 'agent2@estatehub.app', phone: '+919100000002', role: 'AGENT', isActive: true, avatarUrl: 'https://picsum.photos/seed/agent-1/200/200', propertiesCount: 38),
        const AdminUser(id: 'agent-3', fullName: 'Kabir Nair', email: 'agent3@estatehub.app', phone: '+919100000003', role: 'AGENT', isActive: true, avatarUrl: 'https://picsum.photos/seed/agent-2/200/200', propertiesCount: 27),
        const AdminUser(id: 'u1', fullName: 'Ishaan Gupta', email: 'user1@estatehub.app', phone: '+919200000001', role: 'USER', isActive: true, avatarUrl: 'https://picsum.photos/seed/user-0/200/200'),
        const AdminUser(id: 'u2', fullName: 'Ananya Rao', email: 'user2@estatehub.app', phone: '+919200000002', role: 'USER', isActive: true, avatarUrl: 'https://picsum.photos/seed/user-1/200/200'),
        const AdminUser(id: 'u3', fullName: 'Vivaan Patel', email: 'user3@estatehub.app', phone: '+919200000003', role: 'USER', isActive: false, avatarUrl: 'https://picsum.photos/seed/user-2/200/200'),
      ];

  List<BannerModel> _mockBanners() => const [
        BannerModel(id: 'b1', title: 'Find your dream home', imageUrl: 'https://picsum.photos/seed/banner-home/1200/400', position: 'HOME_TOP', isActive: true),
        BannerModel(id: 'b2', title: 'Zero brokerage this season', imageUrl: 'https://picsum.photos/seed/banner-offer/1200/400', position: 'HOME_MIDDLE', isActive: true),
      ];
}

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(ref.watch(dioProvider)),
);
