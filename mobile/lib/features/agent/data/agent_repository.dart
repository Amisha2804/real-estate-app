import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/dio_client.dart';
import '../../property/domain/property_model.dart';
import '../../property/data/dummy_data.dart';
import '../domain/agent_models.dart';

class AgentRepository {
  AgentRepository(this._dio);
  final Dio _dio;

  Future<AgentAnalytics> analytics() async {
    if (AppConfig.useMockData) return _mockAnalytics();
    final res = await _dio.get('/agents/analytics');
    return AgentAnalytics.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<List<Property>> myListings() async {
    if (AppConfig.useMockData) {
      // Pretend the logged-in agent owns the first few listings.
      return kDummyProperties.take(4).toList();
    }
    final res = await _dio.get('/properties/mine/list');
    final list = (res.data['data'] as List).cast<Map<String, dynamic>>();
    return list.map(Property.fromJson).toList();
  }

  Future<List<LeadModel>> leads({String? status}) async {
    if (AppConfig.useMockData) {
      final all = _mockLeads();
      return status == null ? all : all.where((l) => l.status == status).toList();
    }
    final res = await _dio.get('/leads/mine', queryParameters: {if (status != null) 'status': status});
    final list = (res.data['data'] as List).cast<Map<String, dynamic>>();
    return list.map(LeadModel.fromJson).toList();
  }

  Future<void> updateLeadStatus(String id, String status) async {
    if (AppConfig.useMockData) return;
    await _dio.patch('/leads/$id', data: {'status': status});
  }

  /// Returns the created property id (null in mock mode) so images can be attached.
  Future<String?> createProperty(Map<String, dynamic> body) async {
    if (AppConfig.useMockData) return null;
    final res = await _dio.post('/properties', data: body);
    return res.data['data']?['id'] as String?;
  }

  Future<void> updateProperty(String id, Map<String, dynamic> body) async {
    if (AppConfig.useMockData) return;
    await _dio.patch('/properties/$id', data: body);
  }

  Future<void> deleteProperty(String id) async {
    if (AppConfig.useMockData) return;
    await _dio.delete('/properties/$id');
  }

  Future<List<SubscriptionPlanModel>> plans() async {
    if (AppConfig.useMockData) return _mockPlans();
    final res = await _dio.get('/subscriptions/plans');
    final list = (res.data['data'] as List).cast<Map<String, dynamic>>();
    return list.map(SubscriptionPlanModel.fromJson).toList();
  }

  Future<void> subscribe(String planId) async {
    if (AppConfig.useMockData) return;
    await _dio.post('/subscriptions/subscribe', data: {'planId': planId});
  }

  // ───────────── Mock builders ─────────────

  AgentAnalytics _mockAnalytics() => AgentAnalytics(
        totalListings: 4,
        activeListings: 3,
        pendingListings: 1,
        soldListings: 0,
        totalViews: kDummyProperties.take(4).fold(0, (s, p) => s + p.viewsCount),
        totalFavorites: 27,
        totalVisits: 12,
        totalLeads: 8,
        newLeads: 3,
        convertedLeads: 2,
        subscriptionPlan: 'Professional',
        topProperties: kDummyProperties
            .take(4)
            .map((p) => TopProperty(
                  id: p.id,
                  slug: p.slug,
                  title: p.title,
                  views: p.viewsCount,
                  favorites: 5 + (p.viewsCount % 11),
                  leads: 1 + (p.viewsCount % 4),
                  status: 'APPROVED',
                ))
            .toList(),
        recentLeads: _mockLeads().take(4).toList(),
      );

  List<LeadModel> _mockLeads() => [
        LeadModel(
          id: 'l1',
          name: 'Ishaan Gupta',
          phone: '+919200000001',
          message: 'Is this still available? Can I schedule a visit?',
          status: 'NEW',
          propertyTitle: kDummyProperties.first.title,
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        LeadModel(
          id: 'l2',
          name: 'Ananya Rao',
          phone: '+919200000002',
          message: 'Interested, please call.',
          status: 'CONTACTED',
          propertyTitle: kDummyProperties[1].title,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        LeadModel(
          id: 'l3',
          name: 'Vivaan Patel',
          phone: '+919200000003',
          message: 'Looking for a 2BHK around this budget.',
          status: 'IN_PROGRESS',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
        LeadModel(
          id: 'l4',
          name: 'Walk-in Enquiry',
          phone: '+919300000001',
          status: 'CONVERTED',
          propertyTitle: kDummyProperties[2].title,
          createdAt: DateTime.now().subtract(const Duration(days: 4)),
        ),
      ];

  List<SubscriptionPlanModel> _mockPlans() => const [
        SubscriptionPlanModel(
          id: 'starter',
          name: 'Starter',
          priceCents: 0,
          currency: 'INR',
          interval: 'MONTH',
          listingLimit: 3,
          features: ['Up to 3 active listings', 'Basic analytics', 'Email support'],
        ),
        SubscriptionPlanModel(
          id: 'professional',
          name: 'Professional',
          priceCents: 99900,
          currency: 'INR',
          interval: 'MONTH',
          listingLimit: 25,
          features: ['Up to 25 listings', 'Featured listings', 'Lead management', 'Priority support'],
        ),
        SubscriptionPlanModel(
          id: 'enterprise',
          name: 'Enterprise',
          priceCents: 299900,
          currency: 'INR',
          interval: 'MONTH',
          listingLimit: 1000,
          features: ['Unlimited listings', 'Top placement', 'Advanced analytics', 'Dedicated manager'],
        ),
      ];
}

final agentRepositoryProvider = Provider<AgentRepository>(
  (ref) => AgentRepository(ref.watch(dioProvider)),
);
