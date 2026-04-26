// SkillConnect — Message & Conversation Models

class ChatParticipant {
  final int id;
  final String name;
  final String? imageUrl;
  ChatParticipant({required this.id, required this.name, this.imageUrl});

  factory ChatParticipant.fromJson(Map<String, dynamic> json) => ChatParticipant(
        id: json['id'],
        name: json['name'],
        imageUrl: json['image_url'],
      );
}

class Conversation {
  final int id;
  final int customerId;
  final int workerId;
  final int? bookingId;
  final String createdAt;
  final String updatedAt;
  final ChatParticipant? otherParty;
  final String? lastMessage;
  final String? lastMessageAt;
  final int unreadCount;

  Conversation({
    required this.id,
    required this.customerId,
    required this.workerId,
    this.bookingId,
    required this.createdAt,
    required this.updatedAt,
    this.otherParty,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    final op = json['other_party'] as Map<String, dynamic>?;
    return Conversation(
      id: json['id'],
      customerId: json['customer_id'],
      workerId: json['worker_id'],
      bookingId: json['booking_id'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      otherParty: op != null ? ChatParticipant.fromJson(op) : null,
      lastMessage: json['last_message'],
      lastMessageAt: json['last_message_at'],
      unreadCount: json['unread_count'] ?? 0,
    );
  }
}

class Message {
  final int id;
  final int conversationId;
  final int senderId;
  final String content;
  final bool isRead;
  final String createdAt;

  Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    required this.isRead,
    required this.createdAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id: json['id'],
        conversationId: json['conversation_id'],
        senderId: json['sender_id'],
        content: json['content'],
        isRead: json['is_read'] ?? false,
        createdAt: json['created_at'],
      );
}