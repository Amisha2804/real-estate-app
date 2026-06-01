import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/status_chip.dart';
import '../application/agent_providers.dart';
import '../data/agent_repository.dart';
import '../domain/agent_models.dart';

class AgentLeadsScreen extends ConsumerWidget {
  const AgentLeadsScreen({super.key});

  static const _statuses = ['ALL', 'NEW', 'CONTACTED', 'IN_PROGRESS', 'CONVERTED', 'LOST'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(leadStatusFilterProvider);
    final async = ref.watch(agentLeadsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Leads')),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: _statuses.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final s = _statuses[i];
                final active = (filter ?? 'ALL') == s;
                return ChoiceChip(
                  label: Text(s == 'ALL' ? 'All' : _pretty(s)),
                  selected: active,
                  onSelected: (_) =>
                      ref.read(leadStatusFilterProvider.notifier).state = s == 'ALL' ? null : s,
                );
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(agentLeadsProvider),
              child: async.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => EmptyState(title: 'Could not load leads', message: '$e'),
                data: (leads) {
                  if (leads.isEmpty) {
                    return const EmptyState(
                      title: 'No leads yet',
                      message: 'New enquiries on your listings will show up here.',
                      icon: Icons.inbox_outlined,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: leads.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _leadCard(context, ref, leads[i]),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _pretty(String s) =>
      s.replaceAll('_', ' ').toLowerCase().replaceFirstMapped(RegExp(r'^\w'), (m) => m[0]!.toUpperCase());

  Widget _leadCard(BuildContext context, WidgetRef ref, LeadModel l) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                    Text(Formatters.relativeTime(l.createdAt), style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              StatusChip(l.status),
            ],
          ),
          if (l.propertyTitle != null) ...[
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.home_work_outlined, size: 15, color: AppColors.textTertiary),
              const SizedBox(width: 6),
              Expanded(child: Text(l.propertyTitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium)),
            ]),
          ],
          if (l.message != null) ...[
            const SizedBox(height: 8),
            Text(l.message!, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              _action(Icons.call_rounded, 'Call', AppColors.primary, () {}),
              const SizedBox(width: 10),
              _action(Icons.check_circle_outline_rounded, 'Update', AppColors.info,
                  () => _updateStatus(context, ref, l)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _action(IconData icon, String label, Color color, VoidCallback onTap) => Expanded(
        child: OutlinedButton.icon(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(foregroundColor: color, side: BorderSide(color: color.withOpacity(.4)), minimumSize: const Size.fromHeight(44)),
          icon: Icon(icon, size: 18),
          label: Text(label),
        ),
      );

  void _updateStatus(BuildContext context, WidgetRef ref, LeadModel l) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            Text('Update lead status', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            for (final s in ['NEW', 'CONTACTED', 'IN_PROGRESS', 'CONVERTED', 'LOST'])
              ListTile(
                leading: StatusChip(s),
                title: Text(_pretty(s)),
                onTap: () async {
                  Navigator.pop(context);
                  await ref.read(agentRepositoryProvider).updateLeadStatus(l.id, s);
                  ref.invalidate(agentLeadsProvider);
                },
              ),
          ],
        ),
      ),
    );
  }
}
