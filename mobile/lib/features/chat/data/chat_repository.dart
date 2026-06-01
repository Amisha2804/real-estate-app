import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/dio_client.dart';
import '../domain/chat_models.dart';

class ChatRepository {
  ChatRepository(this._dio);
  final Dio _dio;

  Future<List<ConversationModel>> conversations() async {
    if (AppConfig.useMockData) return _mockConversations;
    final res = await _dio.get('/chat/conversations');
    return (res.data['data'] as List)
        .map((e) => ConversationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<MessageModel>> messages(String conversationId) async {
    if (AppConfig.useMockData) return _mockMessages();
    final res = await _dio.get('/chat/conversations/$conversationId/messages');
    return (res.data['data'] as List)
        .map((e) => MessageModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<MessageModel> send(String conversationId, String content) async {
    if (AppConfig.useMockData) {
      return MessageModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        senderId: 'me',
        content: content,
        createdAt: DateTime.now(),
      );
    }
    final res = await _dio.post('/chat/conversations/$conversationId/messages', data: {'content': content});
    return MessageModel.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<void> markRead(String conversationId) async {
    if (AppConfig.useMockData) return;
    await _dio.post('/chat/conversations/$conversationId/read');
  }

  /// Get-or-create a conversation with an agent (optionally about a property).
  /// Returns the conversation id.
  Future<String> startConversation(String targetUserId, {String? propertyId}) async {
    if (AppConfig.useMockData) return 'c1';
    final res = await _dio.post('/chat/conversations', data: {
      'targetUserId': targetUserId,
      if (propertyId != null) 'propertyId': propertyId,
    });
    return res.data['data']['id'] as String;
  }

  // ───────────── Mock ─────────────

  static final _mockConversations = [
    ConversationModel(
      id: 'c1',
      participantName: 'Aarav Mehta',
      participantAvatar: 'https://picsum.photos/seed/agent-0/200/200',
      lastMessage: 'Sure, you can visit this weekend.',
      lastMessageAt: DateTime.now().subtract(const Duration(minutes: 5)),
      unreadCount: 2,
      propertyTitle: '3 BHK Sea-facing Apartment in Bandra',
    ),
    ConversationModel(
      id: 'c2',
      participantName: 'Diya Sharma',
      participantAvatar: 'https://picsum.photos/seed/agent-1/200/200',
      lastMessage: 'The villa is still available!',
      lastMessageAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    ConversationModel(
      id: 'c3',
      participantName: 'Kabir Nair',
      participantAvatar: 'https://picsum.photos/seed/agent-2/200/200',
      lastMessage: 'Let me share more photos.',
      lastMessageAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  List<MessageModel> _mockMessages() => [
        MessageModel(id: 'm1', senderId: 'me', content: 'Hi, is the Bandra apartment available?', createdAt: DateTime.now().subtract(const Duration(minutes: 12))),
        MessageModel(id: 'm2', senderId: 'them', content: 'Yes it is! Would you like a visit?', createdAt: DateTime.now().subtract(const Duration(minutes: 10))),
        MessageModel(id: 'm3', senderId: 'me', content: 'Yes, this weekend works.', createdAt: DateTime.now().subtract(const Duration(minutes: 6))),
        MessageModel(id: 'm4', senderId: 'them', content: 'Sure, you can visit this weekend.', createdAt: DateTime.now().subtract(const Duration(minutes: 5))),
      ];
}

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(ref.watch(dioProvider)),
);

final conversationsProvider = FutureProvider<List<ConversationModel>>(
  (ref) => ref.watch(chatRepositoryProvider).conversations(),
);
