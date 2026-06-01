import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../property/domain/property_model.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';

final adminDashboardProvider = FutureProvider<AdminDashboard>(
  (ref) => ref.watch(adminRepositoryProvider).dashboard(),
);

final adminReportsProvider = FutureProvider<AdminReports>(
  (ref) => ref.watch(adminRepositoryProvider).reports(),
);

/// User-management filters.
final userRoleFilterProvider = StateProvider<String?>((ref) => null);
final userSearchProvider = StateProvider<String>((ref) => '');

final adminUsersProvider = FutureProvider<List<AdminUser>>((ref) {
  final role = ref.watch(userRoleFilterProvider);
  final q = ref.watch(userSearchProvider);
  return ref.watch(adminRepositoryProvider).users(role: role, q: q);
});

final adminAgentsProvider = FutureProvider<List<AdminUser>>(
  (ref) => ref.watch(adminRepositoryProvider).agents(),
);

final pendingPropertiesProvider = FutureProvider<List<Property>>(
  (ref) => ref.watch(adminRepositoryProvider).properties(status: 'PENDING'),
);

final adminBannersProvider = FutureProvider<List<BannerModel>>(
  (ref) => ref.watch(adminRepositoryProvider).banners(),
);
