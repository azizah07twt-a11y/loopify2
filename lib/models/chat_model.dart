class ChatModel {
  final String conversationId;
  final String userId;
  final String name;
  final String? avatarUrl;
  final String lastMessage;
  final DateTime? lastMessageAt;

  ChatModel({
    required this.conversationId,
    required this.userId,
    required this.name,
    this.avatarUrl,
    required this.lastMessage,
    this.lastMessageAt,
  });

  factory ChatModel.fromMap(Map<String, dynamic> map) {
    final profile = map['profile'] as Map<String, dynamic>?;

    return ChatModel(
      conversationId: map['conversation_id'].toString(),
      userId: map['user_id'].toString(),
      name: profile?['name']?.toString() ?? 'Pengguna',
      avatarUrl: profile?['avatar_url']?.toString(),
      lastMessage: map['last_message']?.toString() ?? '',
      lastMessageAt: map['last_message_at'] == null
          ? null
          : DateTime.tryParse(
              map['last_message_at'].toString(),
            ),
    );
  }
}