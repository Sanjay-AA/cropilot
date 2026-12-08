import '../../../core/network/api_client.dart';
import '../../my_farm/models/farm_models.dart';

class SoilMoisturePoint {
  const SoilMoisturePoint({required this.date, required this.moisturePct});

  final String date;
  final double moisturePct;

  factory SoilMoisturePoint.fromJson(Map<String, dynamic> json) {
    return SoilMoisturePoint(
      date: asNullableString(json['date']) ?? '',
      moisturePct: asNullableDouble(json['moisture_pct']) ?? 0,
    );
  }
}

class IrrigationRecommendation {
  const IrrigationRecommendation({
    this.plotId,
    this.plotName,
    this.crop,
    required this.status,
    this.depthRangeMm,
    required this.reason,
    this.reasonCode,
    this.reasonParams,
    this.missingInputs = const [],
    required this.source,
    required this.defaultsNotice,
  });

  final String? plotId;
  final String? plotName;
  final String? crop;
  final String status;
  final String? depthRangeMm;
  final String reason;
  final String? reasonCode;
  final Map<String, dynamic>? reasonParams;
  final List<String> missingInputs;
  final String source;
  final String defaultsNotice;

  factory IrrigationRecommendation.fromJson(Map<String, dynamic> json) {
    final rawMissing = json['missing_inputs'];
    return IrrigationRecommendation(
      plotId: asNullableString(json['plot_id']),
      plotName: asNullableString(json['plot_name']),
      crop: asNullableString(json['crop']),
      status: asNullableString(json['status']) ?? 'insufficient_data',
      depthRangeMm: asNullableString(json['depth_range_mm']),
      reason: asNullableString(json['reason']) ?? '',
      reasonCode: asNullableString(json['reason_code']),
      reasonParams: json['reason_params'] is Map<String, dynamic>
          ? json['reason_params'] as Map<String, dynamic>
          : null,
      missingInputs: rawMissing is List
          ? rawMissing.whereType<String>().toList()
          : const [],
      source: asNullableString(json['source']) ?? 'unavailable',
      defaultsNotice: asNullableString(json['defaults_notice']) ??
          'prototype defaults, not agronomically validated',
    );
  }
}

class IrrigationLogItem {
  const IrrigationLogItem({
    required this.id,
    required this.farmId,
    this.plotId,
    required this.irrigatedAt,
    this.litres,
    this.minutes,
    this.method,
    this.note,
  });

  final String id;
  final String farmId;
  final String? plotId;
  final String irrigatedAt;
  final double? litres;
  final double? minutes;
  final String? method;
  final String? note;

  factory IrrigationLogItem.fromJson(Map<String, dynamic> json) {
    return IrrigationLogItem(
      id: asNullableString(json['id']) ?? '',
      farmId: asNullableString(json['farm_id']) ?? '',
      plotId: asNullableString(json['plot_id']),
      irrigatedAt: asNullableString(json['irrigated_at']) ?? '',
      litres: asNullableDouble(json['litres']),
      minutes: asNullableDouble(json['minutes']),
      method: asNullableString(json['method']),
      note: asNullableString(json['note']),
    );
  }
}

class DailyWaterTotal {
  const DailyWaterTotal({required this.date, required this.litres});

  final String date;
  final double litres;

  factory DailyWaterTotal.fromJson(Map<String, dynamic> json) {
    return DailyWaterTotal(
      date: asNullableString(json['date']) ?? '',
      litres: asNullableDouble(json['litres']) ?? 0,
    );
  }
}

class IrrigationLogSummary {
  const IrrigationLogSummary({
    required this.hasLogs,
    this.waterTodayLitres,
    this.waterWeekLitres,
    this.lastIrrigation,
    this.dailyTotals = const [],
  });

  final bool hasLogs;
  final double? waterTodayLitres;
  final double? waterWeekLitres;
  final IrrigationLogItem? lastIrrigation;
  final List<DailyWaterTotal> dailyTotals;

  factory IrrigationLogSummary.fromJson(Map<String, dynamic> json) {
    final lastRaw = json['last_irrigation'];
    final dailyRaw = json['daily_totals'];
    return IrrigationLogSummary(
      hasLogs: json['has_logs'] is bool ? json['has_logs'] as bool : false,
      waterTodayLitres: asNullableDouble(json['water_today_litres']),
      waterWeekLitres: asNullableDouble(json['water_week_litres']),
      lastIrrigation: lastRaw is Map<String, dynamic>
          ? IrrigationLogItem.fromJson(lastRaw)
          : null,
      dailyTotals: dailyRaw is List
          ? dailyRaw
              .whereType<Map<String, dynamic>>()
              .map(DailyWaterTotal.fromJson)
              .toList()
          : const [],
    );
  }
}

class IrrigationSettingsModel {
  const IrrigationSettingsModel({
    this.id,
    required this.farmId,
    this.plotId,
    required this.soilType,
    required this.irrigationMethod,
    this.flowRateLpm,
  });

  final String? id;
  final String farmId;
  final String? plotId;
  final String soilType;
  final String irrigationMethod;
  final double? flowRateLpm;

  factory IrrigationSettingsModel.fromJson(Map<String, dynamic> json) {
    return IrrigationSettingsModel(
      id: asNullableString(json['id']),
      farmId: asNullableString(json['farm_id']) ?? '',
      plotId: asNullableString(json['plot_id']),
      soilType: asNullableString(json['soil_type']) ?? 'loam',
      irrigationMethod: asNullableString(json['irrigation_method']) ?? 'drip',
      flowRateLpm: asNullableDouble(json['flow_rate_lpm']),
    );
  }
}

class IrrigationReminderModel {
  const IrrigationReminderModel({
    required this.id,
    required this.farmId,
    this.plotId,
    required this.title,
    required this.scheduledTime,
    required this.daysOfWeek,
    required this.enabled,
  });

  final String id;
  final String farmId;
  final String? plotId;
  final String title;
  final String scheduledTime;
  final String daysOfWeek;
  final bool enabled;

  factory IrrigationReminderModel.fromJson(Map<String, dynamic> json) {
    return IrrigationReminderModel(
      id: asNullableString(json['id']) ?? '',
      farmId: asNullableString(json['farm_id']) ?? '',
      plotId: asNullableString(json['plot_id']),
      title: asNullableString(json['title']) ?? 'Irrigation Reminder',
      scheduledTime: asNullableString(json['scheduled_time']) ?? '06:30',
      daysOfWeek: asNullableString(json['days_of_week']) ?? 'Daily',
      enabled: json['enabled'] is bool ? json['enabled'] as bool : true,
    );
  }
}

class IrrigationOverview {
  const IrrigationOverview({
    required this.hasFarm,
    required this.hasCoordinates,
    this.farm,
    this.plots = const [],
    required this.weatherSource,
    this.fetchedAt,
    required this.stale,
    this.soilMoisturePct,
    this.soilTemperatureC,
    this.et0TodayMm,
    required this.soilSource,
    this.moistureTrend = const [],
    this.recommendations = const [],
    required this.logSummary,
    required this.defaultsNotice,
  });

  final bool hasFarm;
  final bool hasCoordinates;
  final Farm? farm;
  final List<Plot> plots;
  final String weatherSource;
  final String? fetchedAt;
  final bool stale;
  final double? soilMoisturePct;
  final double? soilTemperatureC;
  final double? et0TodayMm;
  final String soilSource;
  final List<SoilMoisturePoint> moistureTrend;
  final List<IrrigationRecommendation> recommendations;
  final IrrigationLogSummary logSummary;
  final String defaultsNotice;

  factory IrrigationOverview.fromJson(Map<String, dynamic> json) {
    final farmRaw = json['farm'];
    final plotsRaw = json['plots'];
    final trendRaw = json['moisture_trend'];
    final recsRaw = json['recommendations'];
    final logRaw = json['log_summary'];

    return IrrigationOverview(
      hasFarm: json['has_farm'] is bool ? json['has_farm'] as bool : false,
      hasCoordinates:
          json['has_coordinates'] is bool ? json['has_coordinates'] as bool : false,
      farm: farmRaw is Map<String, dynamic> ? Farm.fromJson(farmRaw) : null,
      plots: plotsRaw is List
          ? plotsRaw.whereType<Map<String, dynamic>>().map(Plot.fromJson).toList()
          : const [],
      weatherSource: asNullableString(json['weather_source']) ?? 'unavailable',
      fetchedAt: asNullableString(json['fetched_at']),
      stale: json['stale'] is bool ? json['stale'] as bool : false,
      soilMoisturePct: asNullableDouble(json['soil_moisture_pct']),
      soilTemperatureC: asNullableDouble(json['soil_temperature_c']),
      et0TodayMm: asNullableDouble(json['et0_today_mm']),
      soilSource: asNullableString(json['soil_source']) ?? 'unavailable',
      moistureTrend: trendRaw is List
          ? trendRaw
              .whereType<Map<String, dynamic>>()
              .map(SoilMoisturePoint.fromJson)
              .toList()
          : const [],
      recommendations: recsRaw is List
          ? recsRaw
              .whereType<Map<String, dynamic>>()
              .map(IrrigationRecommendation.fromJson)
              .toList()
          : const [],
      logSummary: logRaw is Map<String, dynamic>
          ? IrrigationLogSummary.fromJson(logRaw)
          : const IrrigationLogSummary(hasLogs: false),
      defaultsNotice: asNullableString(json['defaults_notice']) ??
          'prototype defaults, not agronomically validated',
    );
  }
}
