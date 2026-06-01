import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/admin_providers.dart';
import '../domain/admin_models.dart';

class AdminReportsScreen extends ConsumerWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final async = ref.watch(adminReportsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Reports & Analytics')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(title: 'Could not load reports', message: '$e'),
        data: (r) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _conversionCard(theme, r),
            const SizedBox(height: 20),
            _section(theme, 'Top cities', _bars(theme, r.topCities.map((e) => (e.city, e.listings)).toList(), AppColors.primary)),
            const SizedBox(height: 20),
            _section(theme, 'Listings by type', _bars(theme, r.listingsByType.map((e) => (_pretty(e.type), e.count)).toList(), AppColors.accent)),
            const SizedBox(height: 20),
            _section(theme, 'Top agents', Column(children: r.topAgents.map((a) => _agentRow(theme, a)).toList())),
            const SizedBox(height: 20),
            _section(theme, 'Leads by status', _bars(theme, r.leadsByStatus.map((e) => (_pretty(e.status), e.count)).toList(), AppColors.info)),
          ],
        ),
      ),
    );
  }

  Widget _conversionCard(ThemeData theme, AdminReports r) => Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(gradient: AppColors.brandGradient, borderRadius: BorderRadius.circular(22)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Lead conversion rate', style: TextStyle(color: Colors.white.withOpacity(.85))),
                  const SizedBox(height: 6),
                  Text('${r.conversionRate}%',
                      style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            const Icon(Icons.trending_up_rounded, color: Colors.white, size: 48),
          ],
        ),
      );

  Widget _section(ThemeData theme, String title, Widget child) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: theme.dividerColor),
            ),
            child: child,
          ),
        ],
      );

  Widget _bars(ThemeData theme, List<(String, int)> data, Color color) {
    final max = data.fold<int>(1, (m, e) => e.$2 > m ? e.$2 : m);
    return Column(
      children: data.map((e) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              SizedBox(width: 96, child: Text(e.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium)),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: e.$2 / max,
                    minHeight: 10,
                    backgroundColor: color.withOpacity(.12),
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text('${e.$2}', style: theme.textTheme.titleMedium),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _agentRow(ThemeData theme, ({String name, int listings, int views}) a) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            const CircleAvatar(radius: 16, backgroundColor: AppColors.primarySoft, child: Icon(Icons.person, size: 18, color: AppColors.primary)),
            const SizedBox(width: 12),
            Expanded(child: Text(a.name, style: theme.textTheme.titleMedium)),
            Text('${a.listings} listings • ${Formatters.compact(a.views)} views', style: theme.textTheme.bodyMedium),
          ],
        ),
      );

  static String _pretty(String s) =>
      s.replaceAll('_', ' ').toLowerCase().replaceFirstMapped(RegExp(r'^\w'), (m) => m[0]!.toUpperCase());
}
