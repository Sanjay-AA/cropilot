import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_provider.dart';
import '../../../core/network/api_client.dart';
import '../../my_farm/providers/my_farm_provider.dart';
import '../models/chat_models.dart';

class ShellTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setTab(int index) => state = index;
}

final shellTabIndexProvider = NotifierProvider<ShellTabNotifier, int>(
  ShellTabNotifier.new,
);

class FarmBrainState {
  const FarmBrainState({
    required this.messages,
    this.conversationId,
    this.isSending = false,
    this.sendError,
    this.failedPrompt,
    this.attachedScanId,
    this.attachedScanDate,
    this.prefilledDraft,
  });

  final List<ChatMessage> messages;
  final String? conversationId;
  final bool isSending;
  final String? sendError;
  final String? failedPrompt;
  final String? attachedScanId;
  final String? attachedScanDate;
  final String? prefilledDraft;

  FarmBrainState copyWith({
    List<ChatMessage>? messages,
    String? conversationId,
    bool? isSending,
    String? sendError,
    String? failedPrompt,
    String? attachedScanId,
    String? attachedScanDate,
    String? prefilledDraft,
    bool clearError = false,
    bool clearConversation = false,
    bool clearAttachedScan = false,
    bool clearPrefilledDraft = false,
  }) {
    return FarmBrainState(
      messages: messages ?? this.messages,
      conversationId: clearConversation ? null : (conversationId ?? this.conversationId),
      isSending: isSending ?? this.isSending,
      sendError: clearError ? null : (sendError ?? this.sendError),
      failedPrompt: clearError ? null : (failedPrompt ?? this.failedPrompt),
      attachedScanId: clearAttachedScan ? null : (attachedScanId ?? this.attachedScanId),
      attachedScanDate: clearAttachedScan ? null : (attachedScanDate ?? this.attachedScanDate),
      prefilledDraft: clearPrefilledDraft ? null : (prefilledDraft ?? this.prefilledDraft),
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

  void attachScanContext({
    required String scanId,
    required String scanDate,
    required String prefillMessage,
  }) {
    final current = state.value ?? const FarmBrainState(messages: []);
    state = AsyncData(
      current.copyWith(
        attachedScanId: scanId,
        attachedScanDate: scanDate,
        prefilledDraft: prefillMessage,
      ),
    );
  }

  void clearAttachedScan() {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(clearAttachedScan: true));
  }

  void consumePrefilledDraft() {
    final current = state.value;
    if (current == null || current.prefilledDraft == null) return;
    state = AsyncData(current.copyWith(clearPrefilledDraft: true));
  }

  Future<String?> sendMessage(
    String rawText, {
    String responseStyle = 'default',
  }) async {
    final text = rawText.trim();
    if (text.isEmpty) return null;

    final current = state.value ?? const FarmBrainState(messages: []);
    if (current.isSending) return null;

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

    return _dispatchChat(
      text,
      updatedMessages,
      current.conversationId,
      scanId: current.attachedScanId,
      attachedScanDate: current.attachedScanDate,
      responseStyle: responseStyle,
    );
  }

  Future<String?> retryLastMessage() async {
    final current = state.value;
    final prompt = current?.failedPrompt;
    if (current == null || prompt == null || current.isSending) return null;

    state = AsyncData(
      current.copyWith(isSending: true, clearError: true),
    );
    return _dispatchChat(
      prompt,
      current.messages,
      current.conversationId,
      scanId: current.attachedScanId,
      attachedScanDate: current.attachedScanDate,
    );
  }

  Future<String?> _dispatchChat(
    String prompt,
    List<ChatMessage> messagesWithUser,
    String? conversationId, {
    String? scanId,
    String? attachedScanDate,
    String responseStyle = 'default',
  }) async {
    final api = ref.read(apiClientProvider);
    final farmId = ref.read(myFarmProvider).value?.primaryFarm?.id;
    final body = <String, dynamic>{
      'message': prompt,
      if (conversationId != null && conversationId.isNotEmpty)
        'conversation_id': conversationId,
      if (scanId != null && scanId.isNotEmpty) 'scan_id': scanId,
      if (farmId != null && farmId.isNotEmpty) 'farm_id': farmId,
      if (responseStyle != 'default') 'response_style': responseStyle,
    };

    var receivedAnyToken = false;
    final streamMsgId = 'ai-${DateTime.now().millisecondsSinceEpoch}';
    var streamedText = '';

    try {
      await for (final event in api.postSse(
        '/api/v1/farmbrain/chat/stream',
        body,
        timeoutOverride: const Duration(seconds: 40),
      )) {
        final type = asNullableString(event['type']);
        if (type == 'token') {
          final chunk = asNullableString(event['text']) ?? '';
          if (chunk.isEmpty) continue;
          receivedAnyToken = true;
          streamedText += chunk;
          final partialMsg = ChatMessage(
            id: streamMsgId,
            conversationId: conversationId ?? '',
            role: 'assistant',
            content: streamedText,
            sourceLabel: 'gemini',
          );
          state = AsyncData(
            FarmBrainState(
              messages: [...messagesWithUser, partialMsg],
              conversationId: conversationId,
              isSending: true,
              attachedScanId: scanId,
              attachedScanDate: attachedScanDate,
            ),
          );
        } else if (type == 'done') {
          final finalReply = asNullableString(event['reply']) ?? streamedText;
          final finalConvId = asNullableString(event['conversation_id']) ?? conversationId ?? '';
          final rawFollowUps = event['follow_ups'];
          final followUps = rawFollowUps is List
              ? rawFollowUps.whereType<String>().where((s) => s.trim().isNotEmpty).toList()
              : const <String>[];
          final assistantMsg = ChatMessage(
            id: streamMsgId,
            conversationId: finalConvId,
            role: 'assistant',
            content: finalReply,
            sourceLabel: asNullableString(event['source']) ?? 'gemini',
            followUps: followUps,
          );
          state = AsyncData(
            FarmBrainState(
              messages: [...messagesWithUser, assistantMsg],
              conversationId: finalConvId,
              isSending: false,
              attachedScanId: scanId,
              attachedScanDate: attachedScanDate,
            ),
          );
          return finalReply;
        } else if (type == 'error') {
          throw ApiException(
            code: asNullableString(event['code']) ?? 'gemini_error',
            message: asNullableString(event['message']) ?? 'AI service failed to respond.',
          );
        }
      }
      if (receivedAnyToken && streamedText.isNotEmpty) {
        final assistantMsg = ChatMessage(
          id: streamMsgId,
          conversationId: conversationId ?? '',
          role: 'assistant',
          content: streamedText,
          sourceLabel: 'gemini',
        );
        state = AsyncData(
          FarmBrainState(
            messages: [...messagesWithUser, assistantMsg],
            conversationId: conversationId,
            isSending: false,
            attachedScanId: scanId,
            attachedScanDate: attachedScanDate,
          ),
        );
        return streamedText;
      }
    } on ApiException catch (e) {
      // Fall back to standard JSON endpoint only if stream endpoint isn't available yet
      if (!receivedAnyToken && (e.statusCode == 404 || e.statusCode == 405)) {
        return _dispatchJsonFallback(
          api,
          body,
          prompt,
          messagesWithUser,
          conversationId,
          scanId: scanId,
          attachedScanDate: attachedScanDate,
        );
      }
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
          attachedScanId: scanId,
          attachedScanDate: attachedScanDate,
        ),
      );
      return null;
    } catch (_) {
      if (!receivedAnyToken) {
        return _dispatchJsonFallback(
          api,
          body,
          prompt,
          messagesWithUser,
          conversationId,
          scanId: scanId,
          attachedScanDate: attachedScanDate,
        );
      }
      state = AsyncData(
        FarmBrainState(
          messages: messagesWithUser,
          conversationId: conversationId,
          isSending: false,
          sendError: 'Unable to reach FarmBrain AI. Please retry.',
          failedPrompt: prompt,
          attachedScanId: scanId,
          attachedScanDate: attachedScanDate,
        ),
      );
      return null;
    }

    return _dispatchJsonFallback(
      api,
      body,
      prompt,
      messagesWithUser,
      conversationId,
      scanId: scanId,
      attachedScanDate: attachedScanDate,
    );
  }

  Future<String?> _dispatchJsonFallback(
    ApiClient api,
    Map<String, dynamic> body,
    String prompt,
    List<ChatMessage> messagesWithUser,
    String? conversationId, {
    String? scanId,
    String? attachedScanDate,
  }) async {
    try {
      final json = await api.postJson(
        '/api/v1/farmbrain/chat',
        body,
        timeoutOverride: const Duration(seconds: 40),
      );
      final reply = ChatReply.fromJson(json);
      final assistantMsg = ChatMessage(
        id: 'ai-${DateTime.now().millisecondsSinceEpoch}',
        conversationId: reply.conversationId,
        role: 'assistant',
        content: reply.reply,
        sourceLabel: reply.source ?? 'gemini',
        followUps: reply.followUps,
      );

      state = AsyncData(
        FarmBrainState(
          messages: [...messagesWithUser, assistantMsg],
          conversationId: reply.conversationId,
          isSending: false,
          attachedScanId: scanId,
          attachedScanDate: attachedScanDate,
        ),
      );
      return reply.reply;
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
          attachedScanId: scanId,
          attachedScanDate: attachedScanDate,
        ),
      );
      return null;
    } catch (_) {
      state = AsyncData(
        FarmBrainState(
          messages: messagesWithUser,
          conversationId: conversationId,
          isSending: false,
          sendError: 'Unable to reach FarmBrain AI. Please retry.',
          failedPrompt: prompt,
          attachedScanId: scanId,
          attachedScanDate: attachedScanDate,
        ),
      );
      return null;
    }
  }
}

final farmBrainProvider = AsyncNotifierProvider<FarmBrainNotifier, FarmBrainState>(
  FarmBrainNotifier.new,
);
