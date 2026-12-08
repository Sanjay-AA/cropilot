import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/backend_l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../my_farm/providers/my_farm_provider.dart';
import '../../my_farm/widgets/my_farm_components.dart';
import '../providers/weather_provider.dart';
import '../widgets/weather_hero_cards.dart';

/// Climate Shield screen (Figma node 287:1634).
class ClimateShieldScreen extends ConsumerWidget {
  const ClimateShieldScreen({super.key});

  String _formatHour(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    final hh = dt.hour.toString().padLeft(2, '0');
    return '$hh:00';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(weatherProvider);
    final alertsAsync = ref.watch(weatherAlertsProvider);
    final farms = ref.watch(myFarmProvider).value?.farms ?? const [];
    final selectedFarmId = ref.watch(selectedWeatherFarmIdProvider);
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final c = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.homeClimateShield ?? 'Climate Shield', style: textTheme.titleLarge),
        backgroundColor: c.bgApp,
        elevation: 0,
      ),
      body: weatherAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: WeatherHeroSkeleton(),
        ),
        error: (err, _) {
          final msg = BackendL10n.apiError(context, err);
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ErrorRetryCard(
              message: msg,
              onRetry: () => ref.read(weatherProvider.notifier).refresh(),
            ),
          );
        },
        data: (weather) {
          final current = weather.current;
          final sourceBadge = formatWeatherSourceBadge(weather);
          final next5Hours = weather.hourly.take(5).toList();

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              await Future.wait([
                ref.read(weatherProvider.notifier).refresh(),
                ref.read(weatherAlertsProvider.notifier).refresh(),
              ]);
            },
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                // Farm selector at the top (Figma 287:1634)
                if (farms.isNotEmpty) ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: farms.map((farm) {
                        final active = (selectedFarmId ?? farms.first.id) == farm.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(farm.name),
                            selected: active,
                            onSelected: (_) =>
                                ref.read(selectedWeatherFarmIdProvider.notifier).select(farm.id),
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: active ? AppColors.white : AppColors.textPrimary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],

                // Source & freshness header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        weather.location ?? weather.farmName ?? 'Farm Weather',
                        style: textTheme.titleMedium,
                      ),
                    ),
                    StatusPill(
                      label: sourceBadge,
                      backgroundColor:
                          weather.stale ? const Color(0xFFFFFBEB) : AppColors.primaryTint,
                      textColor: weather.stale ? AppColors.amber : AppColors.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Timezone: ${weather.timezone ?? 'UTC'} · Updated: ${weather.fetchedAt ?? '--'}',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),

                if (weather.source == 'unavailable' || current == null)
                  WeatherUnavailableCard(
                    weather: weather,
                    onRetry: () => ref.read(weatherProvider.notifier).refresh(),
                  )
                else ...[
                  // Hero Card (Figma 287:1634)
                  ClimateShieldHeroCard(weather: weather),
                  const SizedBox(height: AppSpacing.md),

                  // Hourly Forecast (Next 5 hours per Figma 287:1634)
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                l10n?.climate_hourly_forecast ?? 'Hourly Forecast',
                                style: textTheme.titleMedium,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n?.climate_next_5h ?? 'Next 5 hours',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SizedBox(
                          height: 92,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: next5Hours.length,
                            separatorBuilder: (_, _) => const SizedBox(width: 8),
                            itemBuilder: (_, idx) {
                              final h = next5Hours[idx];
                              return Container(
                                width: 64,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.bgSoft,
                                  borderRadius: BorderRadius.circular(AppRadii.lg),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _formatHour(h.time),
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      h.temperatureC != null
                                          ? '${h.temperatureC!.toStringAsFixed(0)}°C'
                                          : '--',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      h.precipitationProbabilityPct != null
                                          ? '${h.precipitationProbabilityPct!.toStringAsFixed(0)}%'
                                          : '--',
                                      style: const TextStyle(fontSize: 10.5, color: AppColors.blue),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // 7-Day Forecast with View Full Forecast button
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                l10n?.homeViewForecast ?? '7-Day Forecast',
                                style: textTheme.titleMedium,
                              ),
                            ),
                            TextButton(
                              onPressed: () =>
                                  context.push('/climate-shield/forecast', extra: weather),
                              child: const Text(
                                'View Full Forecast',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        for (final d in weather.daily.take(4))
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 86,
                                  child: Text(
                                    d.date,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    d.condition ?? '',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${d.tempMinC?.toStringAsFixed(0) ?? '--'}° / ${d.tempMaxC?.toStringAsFixed(0) ?? '--'}°',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Alerts Section
                  alertsAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (alertsData) => SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Weather Alerts', style: textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(alertsData.thresholdNotice, style: textTheme.bodySmall),
                          const SizedBox(height: AppSpacing.sm),
                          if (alertsData.alerts.isEmpty)
                            Text('No active weather alerts.', style: textTheme.bodySmall)
                          else
                            for (final a in alertsData.alerts)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  a.title,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                                ),
                                subtitle: Text(a.message, style: const TextStyle(fontSize: 12)),
                                trailing: TextButton(
                                  onPressed: () => ref
                                      .read(weatherAlertsProvider.notifier)
                                      .dismissAlert(a.alertKey),
                                  child: const Text('Dismiss'),
                                ),
                              ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
