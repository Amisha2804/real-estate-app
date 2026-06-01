class ConversationModel {
  final String id;
  final String participantName;
  final String? participantAvatar;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final String? propertyTitle;

  const ConversationModel({
    required this.id,
    required this.participantName,
    this.participantAvatar,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
    this.propertyTitle,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> j) {
    final p = j['participant'] as Map<String, dynamic>?;
    return ConversationModel(
      id: j['id'] as String,
      participantName: (p?['fullName'] ?? 'User') as String,
      participantAvatar: p?['avatarUrl'] as String?,
      lastMessage: j['lastMessage'] as String?,
      lastMessageAt: DateTime.tryParse((j['lastMessageAt'] ?? '') as String? ?? ''),
      unreadCount: (j['unreadCount'] ?? 0) as int,
      propertyTitle: (j['property'] as Map<String, dynamic>?)?['title'] as String?,
    );
  }
}

class MessageModel {
  final String id;
  final String senderId;
  final String content;
  final DateTime createdAt;

  const MessageModel({
    required this.id,
    required this.senderId,
    required this.content,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> j) => MessageModel(
        id: (j['id'] ?? '') as String,
        senderId: (j['senderId'] ?? (j['sender'] as Map<String, dynamic>?)?['id'] ?? '') as String,
        content: (j['content'] ?? '') as String,
        createdAt: DateTime.tryParse((j['createdAt'] ?? '') as String) ?? DateTime.now(),
      );
}
