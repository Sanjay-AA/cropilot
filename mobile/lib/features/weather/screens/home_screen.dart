import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_provider.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../my_farm/providers/my_farm_provider.dart';
import '../../my_farm/widgets/my_farm_components.dart';
import '../models/weather_models.dart';
import '../providers/weather_provider.dart';

/// Home Dashboard (Figma node 210:35).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onSwitchTab});

  final ValueChanged<int> onSwitchTab;

  String _userName(WidgetRef ref) {
    final user = ref.read(supabaseClientProvider).auth.currentUser;
    final metaName = user?.userMetadata?['full_name'];
    if (metaName is String && metaName.trim().isNotEmpty) {
      return metaName.trim();
    }
    final email = user?.email;
    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }
    return 'Farmer';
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Good Morning', style: textTheme.bodySmall),
                    Text(_userName(ref), style: textTheme.titleLarge),
                  ],
                ),
                Stack(
                  children: [
                    IconButton(
                      tooltip: 'Notifications',
                      onPressed: () => context.push('/notifications'),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.white,
                        side: const BorderSide(color: AppColors.border),
                      ),
                      icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary),
                    ),
                    if (alertCount > 0)
                      Positioned(
                        right: 10,
                        top: 10,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            weatherAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
              ),
              error: (err, _) {
                final msg = err is ApiException ? err.message : 'Unable to load weather.';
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

    if (!weather.hasCoordinates) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Set farm location', style: textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  'Search and save your farm location to see live weather and forecasts.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: () => context.push('/my-farm/register', extra: primaryFarm),
                  child: const Text('Set farm location'),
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
    final tempStr = current?.temperatureC != null
        ? '${current!.temperatureC!.toStringAsFixed(1)}°'
        : '--';
    final condition = current?.condition ?? 'Unavailable';
    final sourceLabel = weather.stale
        ? 'STALE (${weather.source.toUpperCase()})'
        : weather.source.toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Weather Hero Card (Figma 210:35)
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.card),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3086CD), Color(0xFF1B68B2)],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, color: AppColors.white, size: 15),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                weather.location ?? weather.farmName ?? 'Your Farm',
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Source: $sourceLabel · Updated ${_formatUpdated(weather.fetchedAt)}',
                          style: const TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        tempStr,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        condition,
                        style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                      ),
                    ],
                  ),
                ],
              ),
              if (current?.airQualityIndex != null || current?.cloudCoverPct != null) ...[
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    if (current?.airQualityIndex != null)
                      Expanded(
                        child: _GlassMiniTile(
                          label: 'Air Quality Index',
                          value: current!.airQualityIndex!.toStringAsFixed(0),
                        ),
                      ),
                    if (current?.airQualityIndex != null && current?.cloudCoverPct != null)
                      const SizedBox(width: 10),
                    if (current?.cloudCoverPct != null)
                      Expanded(
                        child: _GlassMiniTile(
                          label: 'Cloud Cover',
                          value: '${current!.cloudCoverPct!.toStringAsFixed(0)}%',
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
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
                      color: AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: const Icon(Icons.wb_sunny_outlined, color: AppColors.primary, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text('Climate Shield', style: textTheme.titleMedium)),
                  StatusPill(label: sourceLabel),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (weather.source == 'unavailable' || current == null)
                Text(
                  weather.unavailableReason != null
                      ? 'Weather unavailable (${weather.unavailableReason}). Pull down to retry.'
                      : 'Weather data is currently unavailable. Pull down to retry.',
                  style: textTheme.bodySmall,
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: _MetricTile(
                        label: 'Temperature',
                        value: current.temperatureC != null
                            ? '${current.temperatureC!.toStringAsFixed(1)}°C'
                            : '--',
                      ),
                    ),
                    Expanded(
                      child: _MetricTile(
                        label: 'Humidity',
                        value: current.humidityPct != null
                            ? '${current.humidityPct!.toStringAsFixed(0)}%'
                            : '--',
                      ),
                    ),
                    Expanded(
                      child: _MetricTile(
                        label: 'Rainfall',
                        value: current.precipitationMm != null
                            ? '${current.precipitationMm!.toStringAsFixed(1)} mm'
                            : '--',
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Updated ${_formatUpdated(weather.fetchedAt)}',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(
                onPressed: () => context.push('/climate-shield'),
                child: const Text('Open Climate Shield'),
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
                        Text('NeuroIrrigation', style: textTheme.titleMedium),
                        Text('Model estimate & irrigation logs', style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(
                onPressed: () => context.push('/neuro-irrigation'),
                child: const Text('Open NeuroIrrigation'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GlassMiniTile extends StatelessWidget {
  const _GlassMiniTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.textSlate,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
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
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => onSwitchTab(1),
            borderRadius: BorderRadius.circular(AppRadii.xl),
            child: const SectionCard(
              padding: EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(Icons.document_scanner_outlined, color: AppColors.primary, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Crop Doctor',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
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
            child: const SectionCard(
              padding: EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_outlined, color: AppColors.primary, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'FarmBrain',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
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
