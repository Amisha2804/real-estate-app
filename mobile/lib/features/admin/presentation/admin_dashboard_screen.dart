import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/stat_card.dart';
import '../application/admin_providers.dart';
import '../domain/admin_models.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final async = ref.watch(adminDashboardProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(adminDashboardProvider),
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => EmptyState(title: 'Could not load', message: '$e', icon: Icons.cloud_off_rounded),
          data: (d) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Platform overview', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text('+${d.newUsers30} users and +${d.newProperties30} listings in the last 30 days.',
                  style: theme.textTheme.bodyMedium),
              const SizedBox(height: 20),
              _statGrid(d),
              const SizedBox(height: 24),
              Text('Listings by status', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              _statusBars(theme, d),
              const SizedBox(height: 24),
              Text('Manage', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              _quickActions(context, d),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statGrid(AdminDashboard d) {
    final cards = [
      StatCard(label: 'Users', value: Formatters.compact(d.users), icon: Icons.group_outlined, color: AppColors.primary),
      StatCard(label: 'Agents', value: '${d.agents}', icon: Icons.badge_outlined, color: AppColors.info),
      StatCard(label: 'Properties', value: Formatters.compact(d.properties), icon: Icons.home_work_outlined, color: AppColors.accent),
      StatCard(label: 'Leads', value: Formatters.compact(d.leads), icon: Icons.people_alt_outlined, color: AppColors.success),
    ];
    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth > 720 ? 4 : 2;
      return GridView.count(
        crossAxisCount: cols,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 1.45,
        children: cards,
      );
    });
  }

  Widget _statusBars(ThemeData theme, AdminDashboard d) {
    final entries = d.propertiesByStatus.entries.toList();
    final max = entries.fold<int>(1, (m, e) => e.value > m ? e.value : m);
    final colors = {
      'APPROVED': AppColors.success,
      'PENDING': AppColors.warning,
      'REJECTED': AppColors.error,
      'SOLD': AppColors.info,
      'RENTED': AppColors.primary,
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        children: entries.map((e) {
          final color = colors[e.key] ?? AppColors.textTertiary;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(width: 84, child: Text(_pretty(e.key), style: theme.textTheme.bodyMedium)),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: e.value / max,
                      minHeight: 10,
                      backgroundColor: color.withOpacity(.12),
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('${e.value}', style: theme.textTheme.titleMedium),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _quickActions(BuildContext context, AdminDashboard d) {
    final actions = [
      (Icons.fact_check_outlined, 'Approvals', '${d.pendingApprovals} pending', Routes.adminApprovals, AppColors.warning),
      (Icons.verified_user_outlined, 'Agents', '${d.verifiedAgents}/${d.agents} verified', Routes.adminAgents, AppColors.info),
      (Icons.insights_outlined, 'Reports', 'Analytics', Routes.adminReports, AppColors.primary),
      (Icons.campaign_outlined, 'Broadcast', 'Push notification', Routes.adminBroadcast, AppColors.accent),
      (Icons.view_carousel_outlined, 'Banners', 'Ads & promos', Routes.adminBanners, AppColors.success),
    ];
    return Column(
      children: actions
          .map((a) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(color: a.$5.withOpacity(.12), borderRadius: BorderRadius.circular(12)),
                    child: Icon(a.$1, color: a.$5),
                  ),
                  title: Text(a.$2, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(a.$3),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
                  onTap: () => context.push(a.$4),
                ),
              ))
          .toList(),
    );
  }

  static String _pretty(String s) =>
      s.replaceAll('_', ' ').toLowerCase().replaceFirstMapped(RegExp(r'^\w'), (m) => m[0]!.toUpperCase());
}
