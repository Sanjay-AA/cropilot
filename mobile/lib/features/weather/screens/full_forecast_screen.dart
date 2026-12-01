import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../my_farm/widgets/my_farm_components.dart';
import '../models/weather_models.dart';
import '../widgets/weather_hero_cards.dart';

/// Full 7-Day & 24-Hour Forecast screen opened from Climate Shield's
/// "View Full Forecast" button (built with shared theme components).
class FullForecastScreen extends StatelessWidget {
  const FullForecastScreen({super.key, required this.weather});

  final WeatherPayload weather;

  String _formatHour(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return '${dt.hour.toString().padLeft(2, '0')}:00';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Full Forecast', style: textTheme.titleLarge),
        backgroundColor: AppColors.bgApp,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  weather.location ?? weather.farmName ?? 'Farm Forecast',
                  style: textTheme.titleMedium,
                ),
              ),
              StatusPill(label: formatWeatherSourceBadge(weather)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // 7-Day Daily Breakdown
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('7-Day Daily Forecast', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                for (final d in weather.daily)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 84,
                          child: Text(
                            d.date,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                d.condition ?? 'Unknown',
                                style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
                              ),
                              Text(
                                'Rain: ${d.precipitationSumMm?.toStringAsFixed(1) ?? '--'} mm · Wind: ${d.windSpeedMaxKmh?.toStringAsFixed(0) ?? '--'} km/h',
                                style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${d.tempMinC?.toStringAsFixed(0) ?? '--'}° / ${d.tempMaxC?.toStringAsFixed(0) ?? '--'}°',
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // 24-Hour Breakdown
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('24-Hour Hourly Forecast', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                for (final h in weather.hourly)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 56,
                          child: Text(
                            _formatHour(h.time),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            h.condition ?? '',
                            style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                          ),
                        ),
                        Text(
                          h.precipitationProbabilityPct != null
                              ? '${h.precipitationProbabilityPct!.toStringAsFixed(0)}% rain'
                              : '',
                          style: const TextStyle(fontSize: 11, color: AppColors.blue),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          h.temperatureC != null ? '${h.temperatureC!.toStringAsFixed(1)}°C' : '--',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
