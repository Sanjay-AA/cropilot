import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

enum VoiceLanguage {
  enIn(localeId: 'en-IN', sttPrefix: 'en', shortLabel: 'EN', displayName: 'English'),
  taIn(localeId: 'ta-IN', sttPrefix: 'ta', shortLabel: 'TA', displayName: 'தமிழ்'),
  hiIn(localeId: 'hi-IN', sttPrefix: 'hi', shortLabel: 'HI', displayName: 'हिन्दी');

  const VoiceLanguage({
    required this.localeId,
    required this.sttPrefix,
    required this.shortLabel,
    required this.displayName,
  });

  final String localeId;
  final String sttPrefix;
  final String shortLabel;
  final String displayName;
}

class VoiceLanguageStatus {
  const VoiceLanguageStatus({
    required this.sttAvailable,
    required this.ttsAvailable,
  });

  final bool sttAvailable;
  final bool ttsAvailable;
}

/// Strip markdown and avoid reading the on-screen disclaimer aloud repeatedly.
String prepareSpeechText(String raw) {
  var text = raw
      .replaceAll(
        RegExp(r'AI-suggested,\s*not a confirmed diagnosis\.?', caseSensitive: false),
        '',
      )
      .replaceAll(RegExp(r'[*_`#>]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (text.isEmpty) {
    text = raw.trim();
  }
  return text;
}

class VoiceService {
  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _sttInitialized = false;
  List<LocaleName> _locales = const [];

  Future<Map<VoiceLanguage, VoiceLanguageStatus>> checkLanguageAvailability() async {
    try {
      if (!_sttInitialized) {
        _sttInitialized = await _stt.initialize();
      }
      if (_sttInitialized) {
        _locales = await _stt.locales();
      }
    } catch (_) {
      _sttInitialized = false;
      _locales = const [];
    }

    final result = <VoiceLanguage, VoiceLanguageStatus>{};
    for (final lang in VoiceLanguage.values) {
      final sttOk = _sttInitialized &&
          _locales.any(
            (l) => l.localeId.toLowerCase().replaceAll('_', '-').startsWith(lang.sttPrefix),
          );
      bool ttsOk = false;
      try {
        final avail = await _tts.isLanguageAvailable(lang.localeId);
        ttsOk = avail == true || avail == 1;
      } catch (_) {
        ttsOk = false;
      }
      result[lang] = VoiceLanguageStatus(sttAvailable: sttOk, ttsAvailable: ttsOk);
    }
    return result;
  }

  Future<bool> startListening({
    required VoiceLanguage language,
    required ValueChanged<String> onPartialOrFinal,
    required VoidCallback onDone,
  }) async {
    if (!_sttInitialized) {
      _sttInitialized = await _stt.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            onDone();
          }
        },
      );
    }
    if (!_sttInitialized) return false;

    if (_locales.isEmpty) {
      _locales = await _stt.locales();
    }
    String chosenLocale = language.localeId;
    for (final l in _locales) {
      final norm = l.localeId.toLowerCase().replaceAll('_', '-');
      if (norm == language.localeId.toLowerCase()) {
        chosenLocale = l.localeId;
        break;
      }
      if (norm.startsWith(language.sttPrefix)) {
        chosenLocale = l.localeId;
      }
    }

    await _tts.stop();
    await _stt.listen(
      localeId: chosenLocale,
      listenOptions: SpeechListenOptions(listenMode: ListenMode.confirmation),
      onResult: (result) {
        onPartialOrFinal(result.recognizedWords);
        if (result.finalResult) {
          onDone();
        }
      },
    );
    return true;
  }

  Future<void> stopListening() async {
    try {
      await _stt.stop();
    } catch (_) {}
  }

  Future<void> speak(String rawText, {required VoiceLanguage language}) async {
    final clean = prepareSpeechText(rawText);
    if (clean.isEmpty) return;
    try {
      await _tts.setLanguage(language.localeId);
      await _tts.setSpeechRate(0.48);
      await _tts.speak(clean);
    } catch (_) {}
  }

  Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}

final voiceServiceProvider = Provider<VoiceService>((ref) => VoiceService());
