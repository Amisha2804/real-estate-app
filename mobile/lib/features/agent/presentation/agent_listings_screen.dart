import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/skeletons.dart';
import '../../../core/widgets/status_chip.dart';
import '../../property/domain/property_model.dart';
import '../application/agent_providers.dart';
import '../data/agent_repository.dart';

class AgentListingsScreen extends ConsumerWidget {
  const AgentListingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(agentListingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Listings')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.agentPropertyForm),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Property'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(agentListingsProvider),
        child: async.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(20),
            child: PropertyListSkeleton(),
          ),
          error: (e, _) => EmptyState(title: 'Could not load', message: '$e', icon: Icons.cloud_off_rounded),
          data: (items) {
            if (items.isEmpty) {
              return EmptyState(
                title: 'No listings yet',
                message: 'Add your first property to start receiving leads.',
                icon: Icons.add_home_work_outlined,
                action: PrimaryButton(
                  label: 'Add Property',
                  expanded: false,
                  onPressed: () => context.push(Routes.agentPropertyForm),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (_, i) => _listingTile(context, ref, items[i]),
            );
          },
        ),
      ),
    );
  }

  Widget _listingTile(BuildContext context, WidgetRef ref, Property p) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: AppNetworkImage(url: p.primaryImage, width: 72, height: 72),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMedium)),
                    StatusChip('APPROVED'),
                  ],
                ),
                const SizedBox(height: 4),
                Text(p.locationLabel, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(
                  p.isRent ? Formatters.rent(p.price, currency: p.currency) : Formatters.price(p.price, currency: p.currency),
                  style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'edit') {
                context.push(Routes.agentPropertyForm, extra: p);
              } else if (v == 'delete') {
                final ok = await _confirmDelete(context);
                if (ok == true) {
                  await ref.read(agentRepositoryProvider).deleteProperty(p.id);
                  ref.invalidate(agentListingsProvider);
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) => showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Delete listing?'),
          content: const Text('This action cannot be undone.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: AppColors.error)),
            ),
          ],
        ),
      );
}
