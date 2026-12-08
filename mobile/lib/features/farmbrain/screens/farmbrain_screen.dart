import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/preferences/app_preferences_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../crop_doctor/providers/crop_doctor_provider.dart';
import '../../my_farm/providers/my_farm_provider.dart';
import '../../my_farm/widgets/my_farm_components.dart';
import '../models/chat_models.dart';
import '../providers/farmbrain_provider.dart';
import '../services/voice_service.dart';
import '../widgets/markdown_message_text.dart';

class FarmBrainScreen extends ConsumerStatefulWidget {
  const FarmBrainScreen({super.key});

  @override
  ConsumerState<FarmBrainScreen> createState() => _FarmBrainScreenState();
}

class _FarmBrainScreenState extends ConsumerState<FarmBrainScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  late final VoiceService _voiceService;
  VoiceLanguage _voiceLang = VoiceLanguage.enIn;
  bool _isListening = false;
  bool _isSpeaking = false;
  String? _voiceNotice;
  Map<VoiceLanguage, VoiceLanguageStatus> _langAvailability = const {};

  static VoiceLanguage _voiceLangForCode(String code) {
    switch (code) {
      case 'ta':
        return VoiceLanguage.taIn;
      case 'hi':
        return VoiceLanguage.hiIn;
      default:
        return VoiceLanguage.enIn;
    }
  }

  @override
  void initState() {
    super.initState();
    _voiceService = ref.read(voiceServiceProvider);
    _voiceLang = _voiceLangForCode(
      ref.read(appPreferencesProvider).effectiveVoiceLanguage,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final avail = await _voiceService.checkLanguageAvailability();
      if (mounted) {
        setState(() => _langAvailability = avail);
      }
    });
  }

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
    _voiceService.stopListening();
    _voiceService.stopSpeaking();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send([String? overrideText, String responseStyle = 'default']) async {
    final text = (overrideText ?? _inputController.text).trim();
    if (text.isEmpty) return;
    if (overrideText == null) {
      _inputController.clear();
    }
    final reply = await ref
        .read(farmBrainProvider.notifier)
        .sendMessage(text, responseStyle: responseStyle);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
    if (responseStyle == 'spoken' && reply != null && reply.isNotEmpty && mounted) {
      setState(() => _isSpeaking = true);
      await ref.read(voiceServiceProvider).speak(reply, language: _voiceLang);
      if (mounted) setState(() => _isSpeaking = false);
    }
  }

  Future<void> _toggleVoiceInput() async {
    final voice = ref.read(voiceServiceProvider);
    if (_isListening) {
      await voice.stopListening();
      if (mounted) setState(() => _isListening = false);
      final spoken = _inputController.text.trim();
      if (spoken.isNotEmpty) {
        await _send(null, 'spoken');
      }
      return;
    }

    setState(() {
      _voiceNotice = null;
      _isListening = true;
    });
    final started = await voice.startListening(
      language: _voiceLang,
      onPartialOrFinal: (words) {
        if (!mounted) return;
        _inputController.text = words;
        _inputController.selection = TextSelection.collapsed(offset: words.length);
      },
      onDone: () {
        if (!mounted || !_isListening) return;
        setState(() => _isListening = false);
        final spoken = _inputController.text.trim();
        if (spoken.isNotEmpty) {
          _send(null, 'spoken');
        }
      },
    );

    if (!started && mounted) {
      setState(() {
        _isListening = false;
        _voiceNotice = 'Speech recognition unavailable for ${_voiceLang.displayName} on this device.';
      });
    }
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
          final msg = err is ApiException
              ? err.message
              : 'Could not load FarmBrain chat (${err.runtimeType}): $err';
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
                      Localizations.of<AppLocalizations>(context, AppLocalizations)
                              ?.farmBrainWelcomeTitle ??
                          'Hello, Farmer!',
                      style: textTheme.headlineMedium?.copyWith(fontSize: 26),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Localizations.of<AppLocalizations>(context, AppLocalizations)
                              ?.farmBrainWelcomeSubtitle ??
                          'How can I help you today?',
                      style: textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Localizations.of<AppLocalizations>(context, AppLocalizations)
                              ?.farmBrainWelcomeHint ??
                          'Your intelligent companion for\nsmarter farming decisions.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              Text(
                Localizations.of<AppLocalizations>(context, AppLocalizations)
                        ?.farmBrainSuggestionsTitle ??
                    'Things you can ask',
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: suggestions.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.05,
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
          hint: Localizations.of<AppLocalizations>(context, AppLocalizations)
                  ?.farmBrainInputHint ??
              'Ask FarmBrain anything...',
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
                label: Text(
                  Localizations.of<AppLocalizations>(context, AppLocalizations)
                          ?.farmBrainNewChat ??
                      'New',
                  style: TextStyle(color: context.appColors.primary, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.border),

        // Messages List
        Expanded(
          child: Builder(
            builder: (context) {
              final showTypingIndicator = chatState.isSending &&
                  (chatState.messages.isEmpty || chatState.messages.last.isUser);
              return ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: chatState.messages.length +
                    (showTypingIndicator ? 1 : 0) +
                    (chatState.sendError != null ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index < chatState.messages.length) {
                    final msg = chatState.messages[index];
                    return _MessageBubble(
                      message: msg,
                      onFollowUpTap: chatState.isSending
                          ? null
                          : (question) => _send(question),
                      onSpeak: msg.isUser
                          ? null
                          : () async {
                              setState(() => _isSpeaking = true);
                              await ref
                                  .read(voiceServiceProvider)
                                  .speak(msg.content, language: _voiceLang);
                              if (mounted) setState(() => _isSpeaking = false);
                            },
                    );
                  }
                  if (showTypingIndicator && index == chatState.messages.length) {
                    return const _TypingIndicatorBubble();
                  }
                  return ErrorRetryCard(
                    message: chatState.sendError ?? 'Request failed.',
                    onRetry: () => ref.read(farmBrainProvider.notifier).retryLastMessage(),
                  );
                },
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
    final status = _langAvailability[_voiceLang];
    final sttMissing = status != null && !status.sttAvailable;
    final ttsMissing = status != null && !status.ttsAvailable;

    final c = context.appColors;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 8, AppSpacing.lg, 12),
      decoration: BoxDecoration(
        color: c.bgApp,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Voice language selector (EN / TA / HI)
          Row(
            children: [
              for (final lang in VoiceLanguage.values) ...[
                ChoiceChip(
                  label: Text(lang.shortLabel),
                  selected: _voiceLang == lang,
                  onSelected: isSending
                      ? null
                      : (_) => setState(() {
                            _voiceLang = lang;
                            _voiceNotice = null;
                          }),
                  visualDensity: VisualDensity.compact,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: _voiceLang == lang ? AppColors.white : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              const Spacer(),
              if (_isSpeaking)
                TextButton.icon(
                  onPressed: () async {
                    await ref.read(voiceServiceProvider).stopSpeaking();
                    if (mounted) setState(() => _isSpeaking = false);
                  },
                  icon: const Icon(Icons.volume_off_rounded, size: 15, color: AppColors.error),
                  label: const Text(
                    'Stop voice',
                    style: TextStyle(fontSize: 11, color: AppColors.error),
                  ),
                ),
            ],
          ),
          if (_voiceNotice != null || sttMissing || ttsMissing)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                _voiceNotice ??
                    '${_voiceLang.displayName}: ${sttMissing ? 'speech recognition unavailable' : ''}${sttMissing && ttsMissing ? ' · ' : ''}${ttsMissing ? 'voice playback unavailable' : ''} on this device.',
                style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
              ),
            ),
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
                    hintText: _isListening
                        ? 'Listening (${_voiceLang.displayName})...'
                        : hint,
                    prefixIcon: const Icon(
                      Icons.auto_awesome_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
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
              const SizedBox(width: 6),
              InkWell(
                onTap: isSending ? null : _toggleVoiceInput,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _isListening ? AppColors.error : AppColors.primaryTint,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _isListening ? AppColors.error : AppColors.primaryBorder,
                    ),
                  ),
                  child: Icon(
                    _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                    color: _isListening ? AppColors.white : AppColors.primaryDark,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 6),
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
  const _MessageBubble({
    required this.message,
    this.onSpeak,
    this.onFollowUpTap,
  });

  final ChatMessage message;
  final VoidCallback? onSpeak;
  final void Function(String question)? onFollowUpTap;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    if (message.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12, left: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: c.primary,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(4),
            ),
          ),
          child: Text(
            message.content,
            style: TextStyle(
              color: c.isDark ? const Color(0xFF062111) : AppColors.white,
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
                Icon(Icons.auto_awesome_rounded, size: 14, color: c.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Source: ${(message.sourceLabel ?? 'gemini').toUpperCase()} · AI-suggested, not a confirmed diagnosis',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                      color: c.textMuted,
                    ),
                  ),
                ),
                if (onSpeak != null)
                  IconButton(
                    tooltip: 'Read aloud',
                    onPressed: onSpeak,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(Icons.volume_up_outlined, size: 16, color: c.primary),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            MarkdownMessageText(
              text: message.content,
              baseStyle: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: c.textPrimary,
              ),
            ),
            if (message.followUps.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final q in message.followUps.take(3))
                    ActionChip(
                      label: Text(
                        q,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: c.primaryDark,
                        ),
                      ),
                      backgroundColor: c.primaryTint,
                      side: BorderSide(color: c.border),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onPressed: onFollowUpTap == null ? null : () => onFollowUpTap!(q),
                    ),
                ],
              ),
            ],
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
