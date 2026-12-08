import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../network/api_client.dart';

/// Maps backend codes, enums, and statuses to localized UI strings
/// so raw English backend enums are never shown directly to farmers.
class BackendL10n {
  const BackendL10n._();

  static AppLocalizations? _maybe(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations);

  static String apiError(BuildContext context, Object error) {
    final l10n = _maybe(context);
    if (error is ApiException) {
      switch (error.code) {
        case 'timeout':
          return l10n?.err_timeout ?? error.message;
        case 'network_error':
          return l10n?.err_network ?? error.message;
        case 'gemini_rate_limit':
          return l10n?.err_rate_limit ?? error.message;
        case 'gemini_error':
        case 'gemini_empty_reply':
        case 'gemini_timeout':
          return l10n?.err_ai_failed ?? error.message;
        case 'missing_api_url':
          return l10n?.err_missing_api_url ?? error.message;
        default:
          return error.message;
      }
    }
    return l10n?.err_generic ?? 'Something went wrong. Please retry.';
  }

  static String weatherCondition(BuildContext context, String? raw) {
    final l10n = _maybe(context);
    final norm = (raw ?? '').trim().toLowerCase().replaceAll('_', ' ');
    if (norm.contains('clear')) return l10n?.cond_clear_sky ?? 'Clear Sky';
    if (norm.contains('partly') || norm.contains('partlycloudy')) {
      return l10n?.cond_partly_cloudy ?? 'Partly Cloudy';
    }
    if (norm.contains('overcast')) return l10n?.cond_overcast ?? 'Overcast';
    if (norm.contains('fog')) return l10n?.cond_foggy ?? 'Foggy';
    if (norm.contains('drizzle')) return l10n?.cond_drizzle ?? 'Drizzle';
    if (norm.contains('thunder') || norm.contains('storm')) {
      return l10n?.cond_thunderstorm ?? 'Thunderstorm';
    }
    if (norm.contains('rain') || norm.contains('shower')) {
      return l10n?.cond_rain ?? 'Rain';
    }
    if (norm.contains('snow')) return l10n?.cond_snow ?? 'Snow';
    if (norm.contains('mixed')) return l10n?.cond_mixed ?? 'Mixed Conditions';
    return l10n?.cond_unavailable ?? 'Unavailable';
  }

  static String sourceLabel(BuildContext context, String? source, {bool stale = false}) {
    final l10n = _maybe(context);
    final s = (source ?? '').trim().toLowerCase();
    if (s == 'demo') return l10n?.src_demo ?? 'Demo';
    if (s == 'unavailable' || s.isEmpty) return l10n?.src_unavailable ?? 'Unavailable';
    if (s == 'cached' && stale) return l10n?.src_stale_cached ?? 'Stale · Cached';
    if (s == 'cached') return l10n?.src_cached ?? 'Cached';
    if (s == 'live' || s == 'open-meteo' || s == 'met.no') {
      return l10n?.src_live ?? 'Live';
    }
    return source ?? '';
  }

  static String irrigationStatus(BuildContext context, String? status) {
    final l10n = _maybe(context);
    final s = (status ?? '').trim().toLowerCase().replaceAll('_', ' ');
    if (s.contains('irrigate today') || s == 'irrigate now') {
      return l10n?.irr_status_today ?? 'Irrigate today';
    }
    if (s.contains('within 24') || s.contains('soon')) {
      return l10n?.irr_status_within_24h ?? 'Within 24 hours';
    }
    if (s.contains('not needed') || s == 'skip') {
      return l10n?.irr_status_not_needed ?? 'Not needed';
    }
    if (s.contains('insufficient') || s.contains('unknown')) {
      return l10n?.irr_status_insufficient ?? 'Insufficient data';
    }
    return status ?? (l10n?.irr_status_insufficient ?? 'Insufficient data');
  }

  static String growthStage(BuildContext context, String? stage) {
    final l10n = _maybe(context);
    final s = (stage ?? '').trim().toLowerCase();
    if (s.contains('seedling') || s.contains('nursery')) {
      return l10n?.stage_seedling ?? 'Seedling';
    }
    if (s.contains('vegetative')) return l10n?.stage_vegetative ?? 'Vegetative';
    if (s.contains('flower')) return l10n?.stage_flowering ?? 'Flowering';
    if (s.contains('fruit')) return l10n?.stage_fruiting ?? 'Fruiting';
    if (s.contains('harvest') || s.contains('matur')) {
      return l10n?.stage_harvest ?? 'Harvest';
    }
    if (s.contains('tiller')) return l10n?.stage_tillering ?? 'Tillering';
    if (s.contains('panicle')) return l10n?.stage_panicle ?? 'Panicle initiation';
    return stage ?? '';
  }

  static String cropName(BuildContext context, String? crop) {
    final l10n = _maybe(context);
    switch ((crop ?? '').trim().toLowerCase()) {
      case 'tomato':
        return l10n?.crop_tomato ?? 'Tomato';
      case 'green gram':
        return l10n?.crop_green_gram ?? 'Green Gram';
      case 'black gram':
        return l10n?.crop_black_gram ?? 'Black Gram';
      case 'maize':
        return l10n?.crop_maize ?? 'Maize';
      case 'rice':
      case 'paddy':
        return l10n?.crop_rice ?? 'Rice';
      case 'wheat':
        return l10n?.crop_wheat ?? 'Wheat';
      case 'cotton':
        return l10n?.crop_cotton ?? 'Cotton';
      case 'chilli':
        return l10n?.crop_chilli ?? 'Chilli';
      case 'onion':
        return l10n?.crop_onion ?? 'Onion';
      case 'other':
        return l10n?.crop_other ?? 'Other';
      default:
        return crop ?? '';
    }
  }

  static String alertSeverity(BuildContext context, String? severity) {
    final l10n = _maybe(context);
    switch ((severity ?? '').trim().toLowerCase()) {
      case 'high':
      case 'severe':
        return l10n?.severity_high ?? 'High';
      case 'medium':
      case 'moderate':
        return l10n?.severity_medium ?? 'Medium';
      case 'low':
        return l10n?.severity_low ?? 'Low';
      default:
        return severity ?? '';
    }
  }

  static String areaUnit(BuildContext context, String? unit, num value) {
    final l10n = _maybe(context);
    final count = value == 1 ? 1 : 2;
    switch ((unit ?? 'acres').trim().toLowerCase()) {
      case 'hectare':
      case 'hectares':
      case 'ha':
        return l10n?.unit_hectare(count) ?? (count == 1 ? 'hectare' : 'hectares');
      case 'cent':
      case 'cents':
        return l10n?.unit_cent(count) ?? (count == 1 ? 'cent' : 'cents');
      default:
        return l10n?.unit_acre(count) ?? (count == 1 ? 'acre' : 'acres');
    }
  }

  static String irrigationReason(
    BuildContext context, {
    String? reasonCode,
    Map<String, dynamic>? reasonParams,
    required String fallback,
  }) {
    final l10n = _maybe(context);
    if (l10n == null || reasonCode == null || reasonCode.isEmpty) {
      return fallback;
    }
    final p = reasonParams ?? const <String, dynamic>{};
    switch (reasonCode) {
      case 'irr_missing_inputs':
        return l10n.irr_reason_missing_inputs(p['missing']?.toString() ?? '');
      case 'irr_rain_covers_need':
        return l10n.irr_reason_rain_covers_need(
          p['rain_mm']?.toString() ?? '0',
          cropName(context, p['crop']?.toString()),
          p['need_mm']?.toString() ?? '0',
        );
      case 'irr_moderate_deficit':
        return l10n.irr_reason_moderate_deficit(
          cropName(context, p['crop']?.toString()),
          growthStage(context, p['stage']?.toString()),
        );
      case 'irr_today_deficit':
        return l10n.irr_reason_today_deficit(
          p['et0_mm']?.toString() ?? '0',
          cropName(context, p['crop']?.toString()),
          growthStage(context, p['stage']?.toString()),
        );
      default:
        return fallback;
    }
  }
}
