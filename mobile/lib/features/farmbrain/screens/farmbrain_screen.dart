import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../crop_doctor/providers/crop_doctor_provider.dart';
import '../../my_farm/providers/my_farm_provider.dart';
import '../../my_farm/widgets/my_farm_components.dart';
import '../models/chat_models.dart';
import '../providers/farmbrain_provider.dart';
import '../widgets/markdown_message_text.dart';

class FarmBrainScreen extends ConsumerStatefulWidget {
  const FarmBrainScreen({super.key});

  @override
  ConsumerState<FarmBrainScreen> createState() => _FarmBrainScreenState();
}

class _FarmBrainScreenState extends ConsumerState<FarmBrainScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  List<({String title, String prompt, IconData icon})> _buildSuggestions({
    required bool hasFarm,
    required bool hasScan,
  }) {
    return [
      if (hasScan)
        (
          title: 'Latest Scan',
          prompt: 'Explain my latest scan',
          icon: Icons.document_scanner_outlined,
        ),
      (
        title: 'Spray Safety',
        prompt: 'Is it safe to spray today?',
        icon: Icons.air_rounded,
      ),
      (
        title: 'Irrigation',
        prompt: hasFarm
            ? 'Should I irrigate today?'
            : 'How should I plan irrigation for my crop stage?',
        icon: Icons.water_drop_outlined,
      ),
      (
        title: 'Soil Care',
        prompt: 'How can I improve soil moisture retention?',
        icon: Icons.landscape_outlined,
      ),
      (
        title: 'Crop Health',
        prompt: 'What signs of stress should I watch for in my crop?',
        icon: Icons.eco_outlined,
      ),
      if (!hasScan)
        (
          title: 'Pest Prevention',
          prompt: 'What preventive hygiene practices reduce pests?',
          icon: Icons.shield_outlined,
        ),
    ];
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send([String? overrideText]) {
    final text = (overrideText ?? _inputController.text).trim();
    if (text.isEmpty) return;
    if (overrideText == null) {
      _inputController.clear();
    }
    ref.read(farmBrainProvider.notifier).sendMessage(text);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatAsync = ref.watch(farmBrainProvider);
    final farmState = ref.watch(myFarmProvider).value;
    final scans = ref.watch(cropDoctorProvider).value ?? const [];
    final farm = farmState?.primaryFarm;
    final plots = farmState?.plots ?? const [];

    final draft = chatAsync.value?.prefilledDraft;
    if (draft != null && draft.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _inputController.text = draft;
        _inputController.selection = TextSelection.collapsed(offset: draft.length);
        ref.read(farmBrainProvider.notifier).consumePrefilledDraft();
      });
    }

    final contextSubtitle = farm == null
        ? 'No farm registered yet'
        : '${farm.name} · ${plots.length} plot(s)';

    return SafeArea(
      child: chatAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (err, _) {
          final msg = err is ApiException ? err.message : 'Could not load FarmBrain chat.';
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ErrorRetryCard(
                  message: msg,
                  onRetry: () => ref.read(farmBrainProvider.notifier).refresh(),
                ),
              ],
            ),
          );
        },
        data: (chatState) {
          final hasScan = scans.isNotEmpty || chatState.attachedScanId != null;
          final suggestions = _buildSuggestions(hasFarm: farm != null, hasScan: hasScan);
          if (chatState.messages.isEmpty) {
            return _buildWelcomeView(context, contextSubtitle, chatState, suggestions);
          }
          return _buildConversationView(context, contextSubtitle, chatState);
        },
      ),
    );
  }

  Widget _buildWelcomeView(
    BuildContext context,
    String contextSubtitle,
    FarmBrainState chatState,
    List<({String title, String prompt, IconData icon})> suggestions,
  ) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            children: [
              // Top Brand Header (Figma 241:657)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'C R O P I L O T',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: 600 == 600 ? FontWeight.w600 : FontWeight.w600,
                          letterSpacing: 1.6,
                          color: AppColors.textMuted,
                        ),
                      ),
                      Text('FarmBrain AI', style: textTheme.titleLarge),
                    ],
                  ),
                  IconButton(
                    tooltip: 'Reload history',
                    onPressed: () => ref.read(farmBrainProvider.notifier).refresh(),
                    icon: const Icon(Icons.history_rounded, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Farm Context Pill
              _ContextPill(subtitle: contextSubtitle),
              const SizedBox(height: AppSpacing.lg),

              // AI Orb + Greeting
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const RadialGradient(
                          colors: [
                            Color(0xFF38EF7D),
                            Color(0xFF1C8D48),
                            Color(0xFF145C30),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.28),
                            blurRadius: 24,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: AppColors.white,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Hello, Farmer!',
                      style: textTheme.headlineMedium?.copyWith(fontSize: 26),
                    ),
                    const SizedBox(height: 4),
                    Text('How can I help you today?', style: textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      'Your intelligent companion for\nsmarter farming decisions.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              Text('Things you can ask', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: suggestions.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.55,
                ),
                itemBuilder: (context, index) {
                  final item = suggestions[index];
                  return InkWell(
                    onTap: () => _send(item.prompt),
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    child: SectionCard(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(item.icon, size: 18, color: AppColors.primary),
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            item.prompt,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        _buildInputBar(
          hint: 'Ask FarmBrain anything...',
          chatState: chatState,
        ),
      ],
    );
  }

  Widget _buildConversationView(
    BuildContext context,
    String contextSubtitle,
    FarmBrainState chatState,
  ) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        // Conversation Header (Figma 246:258)
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFF38EF7D), Color(0xFF1C8D48)],
                  ),
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: AppColors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('FarmBrain AI', style: textTheme.titleMedium),
                    Text('Powered by Gemini · $contextSubtitle', style: textTheme.bodySmall),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: chatState.isSending
                    ? null
                    : () => ref.read(farmBrainProvider.notifier).startNewConversation(),
                icon: const Icon(Icons.add_comment_outlined, size: 16, color: AppColors.primary),
                label: const Text(
                  'New',
                  style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.border),

        // Messages List
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: chatState.messages.length +
                (chatState.isSending ? 1 : 0) +
                (chatState.sendError != null ? 1 : 0),
            itemBuilder: (context, index) {
              if (index < chatState.messages.length) {
                return _MessageBubble(message: chatState.messages[index]);
              }
              if (chatState.isSending && index == chatState.messages.length) {
                return const _TypingIndicatorBubble();
              }
              return ErrorRetryCard(
                message: chatState.sendError ?? 'Request failed.',
                onRetry: () => ref.read(farmBrainProvider.notifier).retryLastMessage(),
              );
            },
          ),
        ),

        _buildInputBar(
          hint: 'Continue your conversation...',
          chatState: chatState,
        ),
      ],
    );
  }

  Widget _buildInputBar({required String hint, required FarmBrainState chatState}) {
    final isSending = chatState.isSending;
    final hasAttachedScan = chatState.attachedScanId != null;

    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 8, AppSpacing.lg, 12),
      decoration: const BoxDecoration(
        color: AppColors.bgApp,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasAttachedScan) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InputChip(
                avatar: const Icon(
                  Icons.document_scanner_outlined,
                  size: 16,
                  color: AppColors.primaryDark,
                ),
                label: Text(
                  'Discussing scan from ${chatState.attachedScanDate ?? 'recent'}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
                ),
                backgroundColor: AppColors.primaryTint,
                side: const BorderSide(color: AppColors.primaryBorder),
                deleteIcon: const Icon(Icons.close_rounded, size: 16, color: AppColors.primaryDark),
                onDeleted: () => ref.read(farmBrainProvider.notifier).clearAttachedScan(),
              ),
            ),
          ],
          Row(
        children: [
          Expanded(
            child: TextField(
              controller: _inputController,
              enabled: !isSending,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              decoration: InputDecoration(
                hintText: hint,
                prefixIcon: const Icon(Icons.auto_awesome_outlined, size: 18, color: AppColors.primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  borderSide: const BorderSide(color: AppColors.borderInput),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  borderSide: const BorderSide(color: AppColors.borderInput),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: isSending ? null : () => _send(),
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isSending ? AppColors.textLight : AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send_rounded, color: AppColors.white, size: 19),
            ),
          ),
        ],
      ),
        ],
      ),
    );
  }
}

class _ContextPill extends StatelessWidget {
  const _ContextPill({required this.subtitle});

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.agriculture_rounded, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'My Farm Context',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const StatusPill(label: 'Gemini'),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12, left: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(4),
            ),
          ),
          child: Text(
            message.content,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12, right: 24),
      child: SectionCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome_rounded, size: 14, color: AppColors.primary),
                const SizedBox(width: 6),
                Text(
                  'Source: ${(message.sourceLabel ?? 'gemini').toUpperCase()}',
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            MarkdownMessageText(
              text: message.content,
              baseStyle: const TextStyle(
                fontSize: 13,
                height: 1.45,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingIndicatorBubble extends StatelessWidget {
  const _TypingIndicatorBubble();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 12, right: 64),
      child: SectionCard(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
            ),
            SizedBox(width: 10),
            Text(
              'FarmBrain is thinking...',
              style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
