import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeletons.dart';
import '../../property/domain/property_model.dart';
import '../application/admin_providers.dart';
import '../data/admin_repository.dart';

class AdminApprovalsScreen extends ConsumerWidget {
  const AdminApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(pendingPropertiesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Pending Approvals')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(pendingPropertiesProvider),
        child: async.when(
          loading: () => const Padding(padding: EdgeInsets.all(20), child: PropertyListSkeleton()),
          error: (e, _) => EmptyState(title: 'Could not load', message: '$e'),
          data: (items) {
            if (items.isEmpty) {
              return const EmptyState(
                title: 'All caught up 🎉',
                message: 'No listings are waiting for review.',
                icon: Icons.check_circle_outline_rounded,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (_, i) => _card(context, ref, items[i]),
            );
          },
        ),
      ),
    );
  }

  Widget _card(BuildContext context, WidgetRef ref, Property p) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(aspectRatio: 16 / 9, child: AppNetworkImage(url: p.primaryImage, width: double.infinity)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('${p.locationLabel} • ${Formatters.price(p.price, currency: p.currency)}',
                    style: theme.textTheme.bodyMedium),
                if (p.agent != null) ...[
                  const SizedBox(height: 4),
                  Text('Agent: ${p.agent!.fullName}', style: theme.textTheme.bodyMedium),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _reject(context, ref, p),
                        style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error, side: const BorderSide(color: AppColors.error)),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        label: const Text('Reject'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _approve(context, ref, p),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text('Approve'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _approve(BuildContext context, WidgetRef ref, Property p) async {
    await ref.read(adminRepositoryProvider).moderateProperty(p.id, 'APPROVED');
    ref.invalidate(pendingPropertiesProvider);
    ref.invalidate(adminDashboardProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Approved "${p.title}"')));
    }
  }

  Future<void> _reject(BuildContext context, WidgetRef ref, Property p) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reject listing'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Reason (shared with the agent)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Reject', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (reason == null) return;
    await ref.read(adminRepositoryProvider).moderateProperty(p.id, 'REJECTED', reason: reason);
    ref.invalidate(pendingPropertiesProvider);
    ref.invalidate(adminDashboardProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Rejected "${p.title}"')));
    }
  }
}
