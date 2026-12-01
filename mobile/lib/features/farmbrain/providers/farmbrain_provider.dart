import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_provider.dart';
import '../../../core/network/api_client.dart';
import '../models/chat_models.dart';

class FarmBrainState {
  const FarmBrainState({
    required this.messages,
    this.conversationId,
    this.isSending = false,
    this.sendError,
    this.failedPrompt,
  });

  final List<ChatMessage> messages;
  final String? conversationId;
  final bool isSending;
  final String? sendError;
  final String? failedPrompt;

  FarmBrainState copyWith({
    List<ChatMessage>? messages,
    String? conversationId,
    bool? isSending,
    String? sendError,
    String? failedPrompt,
    bool clearError = false,
    bool clearConversation = false,
  }) {
    return FarmBrainState(
      messages: messages ?? this.messages,
      conversationId: clearConversation ? null : (conversationId ?? this.conversationId),
      isSending: isSending ?? this.isSending,
      sendError: clearError ? null : (sendError ?? this.sendError),
      failedPrompt: clearError ? null : (failedPrompt ?? this.failedPrompt),
    );
  }
}

class FarmBrainNotifier extends AsyncNotifier<FarmBrainState> {
  @override
  Future<FarmBrainState> build() async {
    return _loadHistory();
  }

  Future<FarmBrainState> _loadHistory() async {
    final api = ref.read(apiClientProvider);
    final rows = await api.getJsonList('/api/v1/farmbrain/messages');
    final messages = rows.map(ChatMessage.fromJson).where((m) => m.content.isNotEmpty).toList();
    final convId = messages.isNotEmpty ? messages.last.conversationId : null;
    return FarmBrainState(
      messages: messages,
      conversationId: (convId != null && convId.isNotEmpty) ? convId : null,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_loadHistory);
  }

  void startNewConversation() {
    final current = state.value ?? const FarmBrainState(messages: []);
    state = AsyncData(
      current.copyWith(
        messages: [],
        clearConversation: true,
        clearError: true,
        isSending: false,
      ),
    );
  }

  Future<void> sendMessage(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty) return;

    final current = state.value ?? const FarmBrainState(messages: []);
    if (current.isSending) return;

    final optimisticUser = ChatMessage(
      id: 'local-${DateTime.now().millisecondsSinceEpoch}',
      conversationId: current.conversationId ?? '',
      role: 'user',
      content: text,
      sourceLabel: 'user',
    );

    final updatedMessages = [...current.messages, optimisticUser];
    state = AsyncData(
      current.copyWith(
        messages: updatedMessages,
        isSending: true,
        clearError: true,
      ),
    );

    await _dispatchChat(text, updatedMessages, current.conversationId);
  }

  Future<void> retryLastMessage() async {
    final current = state.value;
    final prompt = current?.failedPrompt;
    if (current == null || prompt == null || current.isSending) return;

    state = AsyncData(
      current.copyWith(isSending: true, clearError: true),
    );
    await _dispatchChat(prompt, current.messages, current.conversationId);
  }

  Future<void> _dispatchChat(
    String prompt,
    List<ChatMessage> messagesWithUser,
    String? conversationId,
  ) async {
    try {
      final api = ref.read(apiClientProvider);
      final json = await api.postJson(
        '/api/v1/farmbrain/chat',
        {
          'message': prompt,
          if (conversationId != null && conversationId.isNotEmpty)
            'conversation_id': conversationId,
        },
        // Backend Gemini timeout is 20s; allow 25s so clean error JSON arrives.
        timeoutOverride: const Duration(seconds: 25),
      );
      final reply = ChatReply.fromJson(json);
      final assistantMsg = ChatMessage(
        id: 'ai-${DateTime.now().millisecondsSinceEpoch}',
        conversationId: reply.conversationId,
        role: 'assistant',
        content: reply.reply,
        sourceLabel: reply.source ?? 'gemini',
      );

      state = AsyncData(
        FarmBrainState(
          messages: [...messagesWithUser, assistantMsg],
          conversationId: reply.conversationId,
          isSending: false,
        ),
      );
    } on ApiException catch (e) {
      final friendly = e.code == 'gemini_rate_limit' || e.statusCode == 429
          ? 'AI is busy, try again'
          : e.message;
      state = AsyncData(
        FarmBrainState(
          messages: messagesWithUser,
          conversationId: conversationId,
          isSending: false,
          sendError: friendly,
          failedPrompt: prompt,
        ),
      );
    } catch (_) {
      state = AsyncData(
        FarmBrainState(
          messages: messagesWithUser,
          conversationId: conversationId,
          isSending: false,
          sendError: 'Unable to reach FarmBrain AI. Please retry.',
          failedPrompt: prompt,
        ),
      );
    }
  }
}

final farmBrainProvider = AsyncNotifierProvider<FarmBrainNotifier, FarmBrainState>(
  FarmBrainNotifier.new,
);
