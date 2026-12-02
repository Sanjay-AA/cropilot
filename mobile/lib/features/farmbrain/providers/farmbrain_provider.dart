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
    try {
      final api = ref.read(apiClientProvider);
      final farmId = ref.read(myFarmProvider).value?.primaryFarm?.id;
      final json = await api.postJson(
        '/api/v1/farmbrain/chat',
        {
          'message': prompt,
          if (conversationId != null && conversationId.isNotEmpty)
            'conversation_id': conversationId,
          if (scanId != null && scanId.isNotEmpty) 'scan_id': scanId,
          if (farmId != null && farmId.isNotEmpty) 'farm_id': farmId,
          if (responseStyle != 'default') 'response_style': responseStyle,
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
