import '../../../core/network/api_client.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.role,
    required this.content,
    this.sourceLabel,
    this.createdAt,
    this.followUps = const [],
  });

  final String id;
  final String conversationId;
  final String role;
  final String content;
  final String? sourceLabel;
  final String? createdAt;
  final List<String> followUps;

  bool get isUser => role == 'user';

  ChatMessage copyWith({
    String? conversationId,
    String? content,
    List<String>? followUps,
  }) {
    return ChatMessage(
      id: id,
      conversationId: conversationId ?? this.conversationId,
      role: role,
      content: content ?? this.content,
      sourceLabel: sourceLabel,
      createdAt: createdAt,
      followUps: followUps ?? this.followUps,
    );
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final rawFollowUps = json['follow_ups'];
    final parsedFollowUps = rawFollowUps is List
        ? rawFollowUps.whereType<String>().where((s) => s.trim().isNotEmpty).toList()
        : const <String>[];
    return ChatMessage(
      id: asNullableString(json['id']) ?? '',
      conversationId: asNullableString(json['conversation_id']) ?? '',
      role: asNullableString(json['role']) ?? 'assistant',
      content: asNullableString(json['content']) ?? '',
      sourceLabel: asNullableString(json['source_label']),
      createdAt: asNullableString(json['created_at']),
      followUps: parsedFollowUps,
    );
  }
}

class ChatReply {
  const ChatReply({
    required this.reply,
    required this.conversationId,
    this.source,
    this.followUps = const [],
  });

  final String reply;
  final String conversationId;
  final String? source;
  final List<String> followUps;

  factory ChatReply.fromJson(Map<String, dynamic> json) {
    final rawFollowUps = json['follow_ups'];
    final parsedFollowUps = rawFollowUps is List
        ? rawFollowUps.whereType<String>().where((s) => s.trim().isNotEmpty).toList()
        : const <String>[];
    return ChatReply(
      reply: asNullableString(json['reply']) ?? '',
      conversationId: asNullableString(json['conversation_id']) ?? '',
      source: asNullableString(json['source']),
      followUps: parsedFollowUps,
    );
  }
}
