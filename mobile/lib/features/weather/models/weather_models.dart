import '../../../core/network/api_client.dart';

class LocationSuggestion {
  const LocationSuggestion({
    required this.name,
    required this.displayName,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final String displayName;
  final double latitude;
  final double longitude;

  factory LocationSuggestion.fromJson(Map<String, dynamic> json) {
    return LocationSuggestion(
      name: asNullableString(json['name']) ?? '',
      displayName: asNullableString(json['display_name']) ?? '',
      latitude: asNullableDouble(json['latitude']) ?? 0,
      longitude: asNullableDouble(json['longitude']) ?? 0,
    );
  }
}

class WeatherCurrent {
  const WeatherCurrent({
    this.temperatureC,
    this.humidityPct,
    this.precipitationMm,
    this.windSpeedKmh,
    this.cloudCoverPct,
    this.airQualityIndex,
    this.isDay,
    this.condition,
    this.observedAt,
  });

  final double? temperatureC;
  final double? humidityPct;
  final double? precipitationMm;
  final double? windSpeedKmh;
  final double? cloudCoverPct;
  final double? airQualityIndex;
  final bool? isDay;
  final String? condition;
  final String? observedAt;

  factory WeatherCurrent.fromJson(Map<String, dynamic> json) {
    final rawIsDay = json['is_day'];
    bool? parsedIsDay;
    if (rawIsDay is bool) {
      parsedIsDay = rawIsDay;
    } else if (rawIsDay is num) {
      parsedIsDay = rawIsDay != 0;
    }
    return WeatherCurrent(
      temperatureC: asNullableDouble(json['temperature_c']),
      humidityPct: asNullableDouble(json['humidity_pct']),
      precipitationMm: asNullableDouble(json['precipitation_mm']),
      windSpeedKmh: asNullableDouble(json['wind_speed_kmh']),
      cloudCoverPct: asNullableDouble(json['cloud_cover_pct']),
      airQualityIndex: asNullableDouble(json['air_quality_index']),
      isDay: parsedIsDay,
      condition: asNullableString(json['condition']),
      observedAt: asNullableString(json['observed_at']),
    );
  }
}

class HourlyWeatherPoint {
  const HourlyWeatherPoint({
    required this.time,
    this.temperatureC,
    this.precipitationProbabilityPct,
    this.precipitationMm,
    this.windSpeedKmh,
    this.condition,
  });

  final String time;
  final double? temperatureC;
  final double? precipitationProbabilityPct;
  final double? precipitationMm;
  final double? windSpeedKmh;
  final String? condition;

  factory HourlyWeatherPoint.fromJson(Map<String, dynamic> json) {
    return HourlyWeatherPoint(
      time: asNullableString(json['time']) ?? '',
      temperatureC: asNullableDouble(json['temperature_c']),
      precipitationProbabilityPct: asNullableDouble(json['precipitation_probability_pct']),
      precipitationMm: asNullableDouble(json['precipitation_mm']),
      windSpeedKmh: asNullableDouble(json['wind_speed_kmh']),
      condition: asNullableString(json['condition']),
    );
  }
}

class DailyWeatherPoint {
  const DailyWeatherPoint({
    required this.date,
    this.tempMaxC,
    this.tempMinC,
    this.precipitationSumMm,
    this.precipitationProbabilityPct,
    this.windSpeedMaxKmh,
    this.condition,
  });

  final String date;
  final double? tempMaxC;
  final double? tempMinC;
  final double? precipitationSumMm;
  final double? precipitationProbabilityPct;
  final double? windSpeedMaxKmh;
  final String? condition;

  factory DailyWeatherPoint.fromJson(Map<String, dynamic> json) {
    return DailyWeatherPoint(
      date: asNullableString(json['date']) ?? '',
      tempMaxC: asNullableDouble(json['temp_max_c']),
      tempMinC: asNullableDouble(json['temp_min_c']),
      precipitationSumMm: asNullableDouble(json['precipitation_sum_mm']),
      precipitationProbabilityPct: asNullableDouble(json['precipitation_probability_pct']),
      windSpeedMaxKmh: asNullableDouble(json['wind_speed_max_kmh']),
      condition: asNullableString(json['condition']),
    );
  }
}

class WeatherPayload {
  const WeatherPayload({
    required this.hasFarm,
    required this.hasCoordinates,
    required this.source,
    required this.stale,
    this.unavailableReason,
    this.farmId,
    this.farmName,
    this.location,
    this.timezone,
    this.fetchedAt,
    this.current,
    this.hourly = const [],
    this.daily = const [],
  });

  final bool hasFarm;
  final bool hasCoordinates;
  final String source;
  final bool stale;
  final String? unavailableReason;
  final String? farmId;
  final String? farmName;
  final String? location;
  final String? timezone;
  final String? fetchedAt;
  final WeatherCurrent? current;
  final List<HourlyWeatherPoint> hourly;
  final List<DailyWeatherPoint> daily;

  factory WeatherPayload.fromJson(Map<String, dynamic> json) {
    final currentRaw = json['current'];
    final hourlyRaw = json['hourly'];
    final dailyRaw = json['daily'];

    return WeatherPayload(
      hasFarm: json['has_farm'] is bool ? json['has_farm'] as bool : false,
      hasCoordinates:
          json['has_coordinates'] is bool ? json['has_coordinates'] as bool : false,
      source: asNullableString(json['source']) ?? 'unavailable',
      stale: json['stale'] is bool ? json['stale'] as bool : false,
      unavailableReason: asNullableString(json['unavailable_reason']),
      farmId: asNullableString(json['farm_id']),
      farmName: asNullableString(json['farm_name']),
      location: asNullableString(json['location']),
      timezone: asNullableString(json['timezone']),
      fetchedAt: asNullableString(json['fetched_at']),
      current:
          currentRaw is Map<String, dynamic> ? WeatherCurrent.fromJson(currentRaw) : null,
      hourly: hourlyRaw is List
          ? hourlyRaw
              .whereType<Map<String, dynamic>>()
              .map(HourlyWeatherPoint.fromJson)
              .toList()
          : const [],
      daily: dailyRaw is List
          ? dailyRaw
              .whereType<Map<String, dynamic>>()
              .map(DailyWeatherPoint.fromJson)
              .toList()
          : const [],
    );
  }
}

class WeatherAlertItem {
  const WeatherAlertItem({
    required this.alertKey,
    required this.alertType,
    required this.severity,
    required this.title,
    required this.message,
  });

  final String alertKey;
  final String alertType;
  final String severity;
  final String title;
  final String message;

  factory WeatherAlertItem.fromJson(Map<String, dynamic> json) {
    return WeatherAlertItem(
      alertKey: asNullableString(json['alert_key']) ?? '',
      alertType: asNullableString(json['alert_type']) ?? '',
      severity: asNullableString(json['severity']) ?? 'low',
      title: asNullableString(json['title']) ?? 'Weather Alert',
      message: asNullableString(json['message']) ?? '',
    );
  }
}

class WeatherAlertsPayload {
  const WeatherAlertsPayload({
    required this.source,
    required this.stale,
    required this.thresholdNotice,
    this.alerts = const [],
  });

  final String source;
  final bool stale;
  final String thresholdNotice;
  final List<WeatherAlertItem> alerts;

  factory WeatherAlertsPayload.fromJson(Map<String, dynamic> json) {
    final rawAlerts = json['alerts'];
    return WeatherAlertsPayload(
      source: asNullableString(json['source']) ?? 'unavailable',
      stale: json['stale'] is bool ? json['stale'] as bool : false,
      thresholdNotice: asNullableString(json['threshold_notice']) ??
          'prototype thresholds, not agronomically validated',
      alerts: rawAlerts is List
          ? rawAlerts
              .whereType<Map<String, dynamic>>()
              .map(WeatherAlertItem.fromJson)
              .where((a) => a.alertKey.isNotEmpty)
              .toList()
          : const [],
    );
  }
}
