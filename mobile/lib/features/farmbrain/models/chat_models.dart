import '../../../core/network/api_client.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.role,
    required this.content,
    this.sourceLabel,
    this.createdAt,
  });

  final String id;
  final String conversationId;
  final String role;
  final String content;
  final String? sourceLabel;
  final String? createdAt;

  bool get isUser => role == 'user';

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: asNullableString(json['id']) ?? '',
      conversationId: asNullableString(json['conversation_id']) ?? '',
      role: asNullableString(json['role']) ?? 'assistant',
      content: asNullableString(json['content']) ?? '',
      sourceLabel: asNullableString(json['source_label']),
      createdAt: asNullableString(json['created_at']),
    );
  }
}

class ChatReply {
  const ChatReply({
    required this.reply,
    required this.conversationId,
    this.source,
  });

  final String reply;
  final String conversationId;
  final String? source;

  factory ChatReply.fromJson(Map<String, dynamic> json) {
    return ChatReply(
      reply: asNullableString(json['reply']) ?? '',
      conversationId: asNullableString(json['conversation_id']) ?? '',
      source: asNullableString(json['source']),
    );
  }
}
