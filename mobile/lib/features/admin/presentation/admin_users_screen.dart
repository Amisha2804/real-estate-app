import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/admin_providers.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';

class AdminUsersScreen extends ConsumerWidget {
  const AdminUsersScreen({super.key});

  static const _roles = ['ALL', 'USER', 'AGENT', 'ADMIN'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminUsersProvider);
    final roleFilter = ref.watch(userRoleFilterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('User Management')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              onChanged: (v) => ref.read(userSearchProvider.notifier).state = v,
              decoration: const InputDecoration(
                hintText: 'Search by name or email',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: _roles.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final r = _roles[i];
                final active = (roleFilter ?? 'ALL') == r;
                return ChoiceChip(
                  label: Text(r == 'ALL' ? 'All' : r[0] + r.substring(1).toLowerCase()),
                  selected: active,
                  onSelected: (_) =>
                      ref.read(userRoleFilterProvider.notifier).state = r == 'ALL' ? null : r,
                );
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(adminUsersProvider),
              child: async.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => EmptyState(title: 'Could not load users', message: '$e'),
                data: (users) {
                  if (users.isEmpty) {
                    return const EmptyState(title: 'No users found', icon: Icons.group_off_outlined);
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: users.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _userTile(context, ref, users[i]),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _userTile(BuildContext context, WidgetRef ref, AdminUser u) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AppNetworkImage(url: u.avatarUrl ?? '', width: 46, height: 46),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(child: Text(u.fullName, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMedium)),
                    const SizedBox(width: 6),
                    _roleBadge(u.role),
                  ],
                ),
                Text(u.email ?? u.phone, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          Switch(
            value: u.isActive,
            activeColor: AppColors.success,
            onChanged: (v) async {
              await ref.read(adminRepositoryProvider).updateUser(u.id, isActive: v);
              ref.invalidate(adminUsersProvider);
            },
          ),
        ],
      ),
    );
  }

  Widget _roleBadge(String role) {
    final color = switch (role) {
      'ADMIN' => AppColors.error,
      'AGENT' => AppColors.info,
      _ => AppColors.textTertiary,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(20)),
      child: Text(role, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
    );
  }
}
