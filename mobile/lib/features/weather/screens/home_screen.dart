import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_provider.dart';
import '../../../core/l10n/backend_l10n.dart';
import '../../../core/l10n/formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../my_farm/providers/my_farm_provider.dart';
import '../../my_farm/widgets/my_farm_components.dart';
import '../models/weather_models.dart';
import '../providers/weather_provider.dart';
import '../widgets/weather_hero_cards.dart';

/// Home Dashboard (Figma node 210:35).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onSwitchTab});

  final ValueChanged<int> onSwitchTab;

  String _greeting(BuildContext context, WidgetRef ref, [DateTime? now]) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final hour = (now ?? DateTime.now()).hour;
    if (l10n != null) {
      if (hour < 12) return l10n.homeGreetingMorning(_userName(context, ref));
      if (hour < 17) return l10n.homeGreetingAfternoon(_userName(context, ref));
      return l10n.homeGreetingEvening(_userName(context, ref));
    }
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _capitalizeWords(String input) {
    final parts = input.trim().split(RegExp(r'\s+'));
    return parts
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase() + p.substring(1))
        .join(' ');
  }

  String _userName(BuildContext context, WidgetRef ref) {
    final user = ref.read(supabaseClientProvider).auth.currentUser;
    final metaName = user?.userMetadata?['full_name'];
    if (metaName is String && metaName.trim().isNotEmpty) {
      return _capitalizeWords(metaName);
    }
    final email = user?.email;
    if (email != null && email.contains('@')) {
      return _capitalizeWords(email.split('@').first);
    }
    return Localizations.of<AppLocalizations>(context, AppLocalizations)
            ?.homeGreetingFarmer ??
        'Farmer';
  }

  String _formatUpdated(String? iso) {
    if (iso == null || iso.isEmpty) return 'Not yet updated';
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return iso;
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(weatherProvider);
    final alertsAsync = ref.watch(weatherAlertsProvider);
    final farmAsync = ref.watch(myFarmProvider);
    final textTheme = Theme.of(context).textTheme;

    final alertCount = alertsAsync.value?.alerts.length ?? 0;

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          await Future.wait([
            ref.read(weatherProvider.notifier).refresh(),
            ref.read(weatherAlertsProvider.notifier).refresh(),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            // Greeting Header (Figma 210:35)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_greeting(context, ref), style: textTheme.bodySmall),
                      Text(
                        _userName(context, ref),
                        style: textTheme.titleLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      children: [
                        IconButton(
                          tooltip: 'Notifications',
                          onPressed: () => context.push('/notifications'),
                          style: IconButton.styleFrom(
                            backgroundColor: context.appColors.surface,
                            side: BorderSide(color: context.appColors.border),
                          ),
                          icon: Icon(
                            Icons.notifications_none_rounded,
                            color: context.appColors.textPrimary,
                          ),
                        ),
                        if (alertCount > 0)
                          Positioned(
                            right: 10,
                            top: 10,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: context.appColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: Localizations.of<AppLocalizations>(
                            context,
                            AppLocalizations,
                          )?.settingsTitle ??
                          'Settings',
                      onPressed: () => context.push('/settings'),
                      style: IconButton.styleFrom(
                        backgroundColor: context.appColors.surface,
                        side: BorderSide(color: context.appColors.border),
                      ),
                      icon: Icon(
                        Icons.settings_outlined,
                        color: context.appColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            weatherAsync.when(
              loading: () => const WeatherHeroSkeleton(),
              error: (err, _) {
                final msg = BackendL10n.apiError(context, err);
                return ErrorRetryCard(
                  message: msg,
                  onRetry: () => ref.read(weatherProvider.notifier).refresh(),
                );
              },
              data: (weather) => _buildBody(
                context,
                ref,
                weather,
                farmAsync.value?.primaryFarm,
                textTheme,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    WeatherPayload weather,
    dynamic primaryFarm,
    TextTheme textTheme,
  ) {
    if (!weather.hasFarm) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EmptyFarmCard(onAddFarm: () => context.push('/my-farm/register')),
          const SizedBox(height: AppSpacing.md),
          _QuickShortcutsRow(onSwitchTab: onSwitchTab),
        ],
      );
    }

    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    if (!weather.hasCoordinates) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n?.homeSetLocationTitle ?? 'Set farm location', style: textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  l10n?.home_set_location_desc ??
                      'Search and save your farm location to see live weather and forecasts.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: () => context.push('/my-farm/register', extra: primaryFarm),
                  child: Text(l10n?.homeSetLocationTitle ?? 'Set farm location'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _QuickShortcutsRow(onSwitchTab: onSwitchTab),
        ],
      );
    }

    final current = weather.current;
    final sourceLabel = BackendL10n.sourceLabel(
      context,
      weather.source,
      stale: weather.stale,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Weather Hero Card (Figma 210:35)
        if (weather.source == 'unavailable' || current == null)
          WeatherUnavailableCard(
            weather: weather,
            onRetry: () => ref.read(weatherProvider.notifier).refresh(),
          )
        else
          HomeWeatherHeroCard(weather: weather),
        const SizedBox(height: AppSpacing.md),

        // Climate Shield Card (Figma 210:35)
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: context.appColors.primaryTint,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Icon(
                      Icons.wb_sunny_outlined,
                      color: context.appColors.primary,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      Localizations.of<AppLocalizations>(context, AppLocalizations)
                              ?.homeClimateShield ??
                          'Climate Shield',
                      style: textTheme.titleMedium,
                    ),
                  ),
                  StatusPill(label: sourceLabel),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (weather.source == 'unavailable' || current == null)
                Text(
                  weather.unavailableReason != null
                      ? (l10n?.home_weather_unavailable_reason(weather.unavailableReason!) ??
                          'Weather unavailable (${weather.unavailableReason}). Pull down to retry.')
                      : (l10n?.home_weather_unavailable_generic ??
                          'Weather data is currently unavailable. Pull down to retry.'),
                  style: textTheme.bodySmall,
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: _MetricTile(
                        label: l10n?.weather_temperature ?? 'Temperature',
                        value: AppFormatters.formatTempC(context, current.temperatureC),
                      ),
                    ),
                    Expanded(
                      child: _MetricTile(
                        label: l10n?.weatherHumidity ?? 'Humidity',
                        value: AppFormatters.formatPercent(context, current.humidityPct),
                      ),
                    ),
                    Expanded(
                      child: _MetricTile(
                        label: l10n?.weather_rainfall ?? 'Rainfall',
                        value: AppFormatters.formatRainMm(context, current.precipitationMm),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n?.home_updated_at(_formatUpdated(weather.fetchedAt)) ??
                    'Updated ${_formatUpdated(weather.fetchedAt)}',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(
                onPressed: () => context.push('/climate-shield'),
                child: Text(l10n?.home_open_climate_shield ?? 'Open Climate Shield'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Quick Shortcuts to Crop Doctor & FarmBrain
        _QuickShortcutsRow(onSwitchTab: onSwitchTab),
        const SizedBox(height: AppSpacing.md),

        // NeuroIrrigation Card (Figma 210:35)
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF3FA),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: const Icon(Icons.water_drop_outlined, color: AppColors.blue, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n?.homeNeuroIrrigation ?? 'NeuroIrrigation', style: textTheme.titleMedium),
                        Text(
                          l10n?.home_neuro_subtitle ?? 'Model estimate & irrigation logs',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(
                onPressed: () => context.push('/neuro-irrigation'),
                child: Text(l10n?.home_open_neuro_irrigation ?? 'Open NeuroIrrigation'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 10.5, color: c.textMuted)),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _QuickShortcutsRow extends StatelessWidget {
  const _QuickShortcutsRow({required this.onSwitchTab});

  final ValueChanged<int> onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => onSwitchTab(1),
            borderRadius: BorderRadius.circular(AppRadii.xl),
            child: SectionCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(Icons.document_scanner_outlined, color: c.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n?.navCropDoctor ?? 'Crop Doctor',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: InkWell(
            onTap: () => onSwitchTab(2),
            borderRadius: BorderRadius.circular(AppRadii.xl),
            child: SectionCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_outlined, color: c.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n?.navFarmBrain ?? 'FarmBrain',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
