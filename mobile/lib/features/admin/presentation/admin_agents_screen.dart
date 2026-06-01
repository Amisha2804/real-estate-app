import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/admin_providers.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';

class AdminAgentsScreen extends ConsumerStatefulWidget {
  const AdminAgentsScreen({super.key});

  @override
  ConsumerState<AdminAgentsScreen> createState() => _AdminAgentsScreenState();
}

class _AdminAgentsScreenState extends ConsumerState<AdminAgentsScreen> {
  // Track verification locally so the toggle reflects instantly (mock mode has no echo).
  final _verified = <String, bool>{};

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(adminAgentsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Agent Verification')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(adminAgentsProvider),
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => EmptyState(title: 'Could not load agents', message: '$e'),
          data: (agents) {
            if (agents.isEmpty) {
              return const EmptyState(title: 'No agents', icon: Icons.badge_outlined);
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: agents.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _agentTile(agents[i]),
            );
          },
        ),
      ),
    );
  }

  Widget _agentTile(AdminUser a) {
    final theme = Theme.of(context);
    // Seed: treat the first two mock agents as already verified.
    final verified = _verified[a.id] ?? (a.id == 'agent-1' || a.id == 'agent-2');
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: AppNetworkImage(url: a.avatarUrl ?? '', width: 52, height: 52),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(child: Text(a.fullName, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMedium)),
                    if (verified) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.verified_rounded, size: 16, color: AppColors.primary),
                    ],
                  ],
                ),
                Text('${a.propertiesCount} listings • ${a.phone}', style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          TextButton(
            onPressed: () async {
              final next = !verified;
              setState(() => _verified[a.id] = next);
              await ref.read(adminRepositoryProvider).verifyAgent(a.id, next);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(next ? 'Verified ${a.fullName}' : 'Unverified ${a.fullName}')),
                );
              }
            },
            child: Text(verified ? 'Unverify' : 'Verify'),
          ),
        ],
      ),
    );
  }
}
