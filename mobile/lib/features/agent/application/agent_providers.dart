import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../property/domain/property_model.dart';
import '../data/agent_repository.dart';
import '../domain/agent_models.dart';

final agentAnalyticsProvider = FutureProvider<AgentAnalytics>(
  (ref) => ref.watch(agentRepositoryProvider).analytics(),
);

final agentListingsProvider = FutureProvider<List<Property>>(
  (ref) => ref.watch(agentRepositoryProvider).myListings(),
);

/// Lead status filter (null = all).
final leadStatusFilterProvider = StateProvider<String?>((ref) => null);

final agentLeadsProvider = FutureProvider<List<LeadModel>>((ref) {
  final status = ref.watch(leadStatusFilterProvider);
  return ref.watch(agentRepositoryProvider).leads(status: status);
});

final subscriptionPlansProvider = FutureProvider<List<SubscriptionPlanModel>>(
  (ref) => ref.watch(agentRepositoryProvider).plans(),
);
