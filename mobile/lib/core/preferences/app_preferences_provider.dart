import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/auth_provider.dart';
import '../auth/demo_provider.dart';

const supportedLanguageCodes = ['en', 'ta', 'hi'];

String resolveDefaultLanguageCode([Locale? platformLocale]) {
  final code = (platformLocale ?? PlatformDispatcher.instance.locale).languageCode;
  if (supportedLanguageCodes.contains(code)) {
    return code;
  }
  return 'en';
}

class AppPreferencesState {
  const AppPreferencesState({
    required this.languageCode,
    required this.hasSelectedLanguage,
    required this.themeMode,
    this.readRepliesAloud = false,
    this.voiceLanguageOverride,
    this.pseudoLanguageEnabled = false,
  });

  final String languageCode;
  final bool hasSelectedLanguage;
  final ThemeMode themeMode;
  final bool readRepliesAloud;
  final String? voiceLanguageOverride;
  final bool pseudoLanguageEnabled;

  Locale get locale => Locale(languageCode);

  String get effectiveVoiceLanguage => voiceLanguageOverride ?? languageCode;

  AppPreferencesState copyWith({
    String? languageCode,
    bool? hasSelectedLanguage,
    ThemeMode? themeMode,
    bool? readRepliesAloud,
    String? voiceLanguageOverride,
    bool clearVoiceOverride = false,
    bool? pseudoLanguageEnabled,
  }) {
    return AppPreferencesState(
      languageCode: languageCode ?? this.languageCode,
      hasSelectedLanguage: hasSelectedLanguage ?? this.hasSelectedLanguage,
      themeMode: themeMode ?? this.themeMode,
      readRepliesAloud: readRepliesAloud ?? this.readRepliesAloud,
      voiceLanguageOverride: clearVoiceOverride
          ? null
          : (voiceLanguageOverride ?? this.voiceLanguageOverride),
      pseudoLanguageEnabled: pseudoLanguageEnabled ?? this.pseudoLanguageEnabled,
    );
  }

  static ThemeMode parseThemeMode(String? raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String serializeThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}

/// Optional pre-loaded SharedPreferences instance provided at app startup.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

class AppPreferencesNotifier extends Notifier<AppPreferencesState> {
  static const _keyLanguage = 'preferred_language';
  static const _keyHasSelectedLanguage = 'has_selected_language';
  static const _keyThemeMode = 'theme_mode';
  static const _keyReadAloud = 'read_replies_aloud';
  static const _keyVoiceLang = 'voice_language_override';

  @override
  AppPreferencesState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    if (prefs == null) {
      return AppPreferencesState(
        languageCode: resolveDefaultLanguageCode(),
        hasSelectedLanguage: true,
        themeMode: ThemeMode.system,
      );
    }
    final savedLang = prefs.getString(_keyLanguage);
    final hasSelected = prefs.getBool(_keyHasSelectedLanguage) ?? (savedLang != null);
    final lang = (savedLang != null && supportedLanguageCodes.contains(savedLang))
        ? savedLang
        : resolveDefaultLanguageCode();
    final theme = AppPreferencesState.parseThemeMode(prefs.getString(_keyThemeMode));
    final readAloud = prefs.getBool(_keyReadAloud) ?? false;
    final voiceLang = prefs.getString(_keyVoiceLang);

    return AppPreferencesState(
      languageCode: lang,
      hasSelectedLanguage: hasSelected,
      themeMode: theme,
      readRepliesAloud: readAloud,
      voiceLanguageOverride: voiceLang,
    );
  }

  Future<void> setLanguage(String code, {bool markSelected = true}) async {
    if (!supportedLanguageCodes.contains(code)) return;
    state = state.copyWith(
      languageCode: code,
      hasSelectedLanguage: markSelected ? true : state.hasSelectedLanguage,
    );
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs?.setString(_keyLanguage, code);
    if (markSelected) {
      await prefs?.setBool(_keyHasSelectedLanguage, true);
    }
    await _syncRemote({'preferred_language': code});
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs?.setString(_keyThemeMode, AppPreferencesState.serializeThemeMode(mode));
    await _syncRemote({'theme_mode': AppPreferencesState.serializeThemeMode(mode)});
  }

  Future<void> setReadRepliesAloud(bool enabled) async {
    state = state.copyWith(readRepliesAloud: enabled);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs?.setBool(_keyReadAloud, enabled);
  }

  Future<void> setVoiceLanguageOverride(String? code) async {
    if (code == null) {
      state = state.copyWith(clearVoiceOverride: true);
      await ref.read(sharedPreferencesProvider)?.remove(_keyVoiceLang);
    } else {
      state = state.copyWith(voiceLanguageOverride: code);
      await ref.read(sharedPreferencesProvider)?.setString(_keyVoiceLang, code);
    }
  }

  void setPseudoLanguageEnabled(bool enabled) {
    state = state.copyWith(pseudoLanguageEnabled: enabled);
  }

  /// Sync remote Supabase profile preferences after sign-in (local-first, then remote).
  Future<void> syncFromProfile() async {
    final supabase = ref.read(supabaseClientProvider);
    final isDemo = ref.read(demoProvider).isDemo;
    if (isDemo || supabase.auth.currentSession == null) return;

    try {
      final api = ref.read(apiClientProvider);
      final remote = await api.getJson('/api/v1/profile/preferences');
      final remoteLang = remote['preferred_language'] as String?;
      final remoteTheme = remote['theme_mode'] as String?;

      final prefs = ref.read(sharedPreferencesProvider);
      final hasLocalLang = prefs?.containsKey(_keyLanguage) ?? false;
      final hasLocalTheme = prefs?.containsKey(_keyThemeMode) ?? false;

      if (!hasLocalLang &&
          remoteLang != null &&
          supportedLanguageCodes.contains(remoteLang)) {
        state = state.copyWith(languageCode: remoteLang, hasSelectedLanguage: true);
        await prefs?.setString(_keyLanguage, remoteLang);
        await prefs?.setBool(_keyHasSelectedLanguage, true);
      } else if (hasLocalLang) {
        await _syncRemote({'preferred_language': state.languageCode});
      }

      if (!hasLocalTheme && remoteTheme != null) {
        final parsed = AppPreferencesState.parseThemeMode(remoteTheme);
        state = state.copyWith(themeMode: parsed);
        await prefs?.setString(_keyThemeMode, remoteTheme);
      } else if (hasLocalTheme) {
        await _syncRemote({'theme_mode': AppPreferencesState.serializeThemeMode(state.themeMode)});
      }
    } catch (_) {
      // Offline or unmigrated profile column; keep local preferences silently.
    }
  }

  Future<void> _syncRemote(Map<String, dynamic> payload) async {
    final supabase = ref.read(supabaseClientProvider);
    final isDemo = ref.read(demoProvider).isDemo;
    if (isDemo || supabase.auth.currentSession == null) return;
    try {
      await ref.read(apiClientProvider).patchJson('/api/v1/profile/preferences', payload);
    } catch (_) {
      // Best-effort sync; local SharedPreferences remains source of truth offline.
    }
  }
}

final appPreferencesProvider =
    NotifierProvider<AppPreferencesNotifier, AppPreferencesState>(
  AppPreferencesNotifier.new,
);
