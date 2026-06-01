import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/application/auth_controller.dart';
import '../application/agent_providers.dart';
import '../domain/agent_models.dart';

class AgentDashboardScreen extends ConsumerWidget {
  const AgentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(authControllerProvider).user;
    final async = ref.watch(agentAnalyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Subscription',
            onPressed: () => context.push(Routes.agentSubscription),
            icon: const Icon(Icons.workspace_premium_outlined),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(agentAnalyticsProvider),
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => EmptyState(title: 'Could not load analytics', message: '$e', icon: Icons.cloud_off_rounded),
          data: (a) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Welcome back, ${(user?.fullName ?? 'Agent').split(' ').first} 👋',
                  style: theme.textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text('Here is how your portfolio is performing.', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 20),
              _statGrid(context, a),
              const SizedBox(height: 24),
              _funnel(theme, a),
              const SizedBox(height: 24),
              Text('Top performing', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              ...a.topProperties.map((p) => _topTile(context, theme, p)),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent leads', style: theme.textTheme.titleLarge),
                  TextButton(onPressed: () {}, child: const Text('See all')),
                ],
              ),
              const SizedBox(height: 4),
              ...a.recentLeads.map((l) => _leadTile(theme, l)),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statGrid(BuildContext context, AgentAnalytics a) {
    final cards = [
      StatCard(label: 'Listings', value: '${a.totalListings}', icon: Icons.home_work_outlined, color: AppColors.primary),
      StatCard(label: 'Total Views', value: Formatters.compact(a.totalViews), icon: Icons.visibility_outlined, color: AppColors.info),
      StatCard(label: 'Leads', value: '${a.totalLeads}', icon: Icons.people_alt_outlined, color: AppColors.accent),
      StatCard(label: 'Visits', value: '${a.totalVisits}', icon: Icons.event_available_outlined, color: AppColors.success),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth > 720 ? 4 : 2;
        return GridView.count(
          crossAxisCount: cols,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 1.45,
          children: cards,
        );
      },
    );
  }

  Widget _funnel(ThemeData theme, AgentAnalytics a) {
    Widget seg(String label, int value, Color color) => Expanded(
          child: Column(
            children: [
              Text('$value', style: theme.textTheme.headlineMedium?.copyWith(color: color)),
              const SizedBox(height: 2),
              Text(label, style: theme.textTheme.bodyMedium),
            ],
          ),
        );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          seg('Active', a.activeListings, AppColors.success),
          _divider(theme),
          seg('Pending', a.pendingListings, AppColors.warning),
          _divider(theme),
          seg('New Leads', a.newLeads, AppColors.info),
          _divider(theme),
          seg('Converted', a.convertedLeads, AppColors.primary),
        ],
      ),
    );
  }

  Widget _divider(ThemeData theme) =>
      Container(width: 1, height: 40, color: theme.dividerColor);

  Widget _topTile(BuildContext context, ThemeData theme, TopProperty p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _miniStat(Icons.visibility_outlined, '${p.views}'),
                    const SizedBox(width: 14),
                    _miniStat(Icons.favorite_border_rounded, '${p.favorites}'),
                    const SizedBox(width: 14),
                    _miniStat(Icons.people_alt_outlined, '${p.leads}'),
                  ],
                ),
              ],
            ),
          ),
          StatusChip(p.status),
        ],
      ),
    );
  }

  Widget _miniStat(IconData icon, String value) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.textTertiary),
          const SizedBox(width: 4),
          Text(value, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        ],
      );

  Widget _leadTile(ThemeData theme, LeadModel l) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primarySoft,
            child: Text(l.name.isNotEmpty ? l.name[0] : '?',
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.name, style: theme.textTheme.titleMedium),
                Text(l.message ?? l.propertyTitle ?? l.phone,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          StatusChip(l.status),
        ],
      ),
    );
  }
}
