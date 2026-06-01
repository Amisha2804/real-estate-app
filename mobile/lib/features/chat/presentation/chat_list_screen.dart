import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/empty_state.dart';
import '../data/chat_repository.dart';
import '../domain/chat_models.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(conversationsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(conversationsProvider),
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => EmptyState(title: 'Could not load chats', message: '$e'),
          data: (chats) {
            if (chats.isEmpty) {
              return const EmptyState(
                title: 'No messages yet',
                message: 'Start a conversation from a property to chat with an agent.',
                icon: Icons.chat_bubble_outline_rounded,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: chats.length,
              separatorBuilder: (_, __) => const Divider(height: 1, indent: 84),
              itemBuilder: (_, i) => _tile(context, chats[i]),
            );
          },
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, ConversationModel c) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AppNetworkImage(url: c.participantAvatar ?? '', width: 52, height: 52),
      ),
      title: Text(c.participantName, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(c.lastMessage ?? c.propertyTitle ?? 'Say hi 👋',
          maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (c.lastMessageAt != null)
            Text(Formatters.relativeTime(c.lastMessageAt!),
                style: const TextStyle(fontSize: 11, color: AppColors.textTertiary)),
          const SizedBox(height: 6),
          if (c.unreadCount > 0)
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
              child: Text('${c.unreadCount}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
      onTap: () => context.push('${Routes.chatThread}/${c.id}', extra: c.participantName),
    );
  }
}
