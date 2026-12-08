import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_client.dart';
import '../../../core/l10n/backend_l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../my_farm/providers/my_farm_provider.dart';
import '../../my_farm/widgets/my_farm_components.dart';
import '../../weather/providers/weather_provider.dart';
import '../models/irrigation_models.dart';
import '../providers/irrigation_provider.dart';

/// NeuroIrrigation main screen (Figma node 289:2507).
class NeuroIrrigationScreen extends ConsumerWidget {
  const NeuroIrrigationScreen({super.key});

  String _formatDate(String? iso) {
    if (iso == null || iso.isEmpty) return 'No irrigation logged';
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return iso;
    return '${dt.month}/${dt.day} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _showLogSheet(
    BuildContext context,
    WidgetRef ref,
    IrrigationOverview overview,
  ) async {
    final farm = overview.farm;
    if (farm == null) return;

    final litresCtrl = TextEditingController();
    final minutesCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String method = 'drip';
    String? plotId = overview.plots.isNotEmpty ? overview.plots.first.id : null;
    bool saving = false;
    String? err;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Log Irrigation', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  'Enter litres or minutes (minutes convert to litres only if flow rate is set).',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                if (err != null) ...[
                  Text(err!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
                  const SizedBox(height: 8),
                ],
                if (overview.plots.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    initialValue: plotId,
                    decoration: const InputDecoration(labelText: 'Plot'),
                    items: overview.plots
                        .map((p) => DropdownMenuItem(value: p.id, child: Text('${p.name} · ${p.crop}')))
                        .toList(),
                    onChanged: (v) => setSheetState(() => plotId = v),
                  ),
                  const SizedBox(height: 10),
                ],
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: litresCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Litres (optional)'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: minutesCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Minutes (optional)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: method,
                  decoration: const InputDecoration(labelText: 'Method'),
                  items: const ['drip', 'sprinkler', 'flood', 'manual']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setSheetState(() => method = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(labelText: 'Note (optional)'),
                ),
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          final litres = double.tryParse(litresCtrl.text.trim());
                          final mins = double.tryParse(minutesCtrl.text.trim());
                          if (litres == null && mins == null) {
                            setSheetState(() => err = 'Enter litres or minutes.');
                            return;
                          }
                          setSheetState(() {
                            saving = true;
                            err = null;
                          });
                          try {
                            await ref.read(irrigationOverviewProvider.notifier).createLog(
                                  farmId: farm.id,
                                  plotId: plotId,
                                  litres: litres,
                                  minutes: mins,
                                  method: method,
                                  note: noteCtrl.text.trim(),
                                );
                            if (ctx.mounted) Navigator.pop(ctx);
                          } on ApiException catch (e) {
                            setSheetState(() {
                              saving = false;
                              err = e.message;
                            });
                          } catch (_) {
                            setSheetState(() {
                              saving = false;
                              err = 'Failed to save log.';
                            });
                          }
                        },
                  child: Text(saving ? 'Saving...' : 'Save Irrigation Log'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewAsync = ref.watch(irrigationOverviewProvider);
    final farms = ref.watch(myFarmProvider).value?.farms ?? const [];
    final selectedFarmId = ref.watch(selectedWeatherFarmIdProvider);
    final textTheme = Theme.of(context).textTheme;

    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final c = context.appColors;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.irrigationTitle ?? 'NeuroIrrigation', style: textTheme.titleLarge),
        backgroundColor: c.bgApp,
        elevation: 0,
      ),
      body: overviewAsync.when(
        loading: () => Center(child: CircularProgressIndicator(color: c.primary)),
        error: (err, _) {
          final msg = BackendL10n.apiError(context, err);
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ErrorRetryCard(
              message: msg,
              onRetry: () => ref.read(irrigationOverviewProvider.notifier).refresh(),
            ),
          );
        },
        data: (overview) {
          if (!overview.hasFarm || overview.farm == null) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: EmptyFarmCard(onAddFarm: () => context.push('/my-farm/register')),
            );
          }

          final farm = overview.farm!;
          final logSummary = overview.logSummary;
          final moistureText = overview.soilMoisturePct != null
              ? '${overview.soilMoisturePct!.toStringAsFixed(0)}%'
              : (l10n?.src_unavailable ?? 'Unavailable');
          final waterTodayText = logSummary.waterTodayLitres != null
              ? '${logSummary.waterTodayLitres!.toStringAsFixed(0)} L'
              : (l10n?.irrigationNoLogs ?? 'No irrigation logged');
          final lastText = logSummary.lastIrrigation != null
              ? _formatDate(logSummary.lastIrrigation!.irrigatedAt)
              : (l10n?.irrigationNoLogs ?? 'No irrigation logged');

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => ref.read(irrigationOverviewProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                // Farm selector
                if (farms.isNotEmpty) ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: farms.map((f) {
                        final active = (selectedFarmId ?? farms.first.id) == f.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(f.name),
                            selected: active,
                            onSelected: (_) =>
                                ref.read(selectedWeatherFarmIdProvider.notifier).select(f.id),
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

                // Blue Hero Card (Figma 289:2507)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadii.card),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E73BE), Color(0xFF155897)],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _HeroMetric(
                              label: l10n?.irrigation_soil_moisture ?? 'Soil Moisture',
                              value: moistureText,
                              source: overview.soilSource == 'Demo'
                                  ? (l10n?.src_demo ?? 'Demo')
                                  : (overview.soilMoisturePct != null
                                      ? (l10n?.irrigationModelEstimate ?? 'Model estimate')
                                      : (l10n?.src_unavailable ?? 'Unavailable')),
                              smallValue: overview.soilMoisturePct == null,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _HeroMetric(
                              label: l10n?.irrigation_water_today ?? 'Water Today',
                              value: waterTodayText,
                              source: overview.soilSource == 'Demo'
                                  ? (l10n?.src_demo ?? 'Demo')
                                  : 'Your log',
                              smallValue: logSummary.waterTodayLitres == null,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _HeroMetric(
                              label: l10n?.irrigation_last_irrigation ?? 'Last Irrigation',
                              value: lastText,
                              source: overview.soilSource == 'Demo'
                                  ? (l10n?.src_demo ?? 'Demo')
                                  : 'Your log',
                              smallValue: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        overview.soilSource == 'Demo'
                            ? 'Demo (simulated), not a sensor reading · Soil Temp: ${overview.soilTemperatureC != null ? '${overview.soilTemperatureC!.toStringAsFixed(1)}°C' : 'Unavailable'}'
                            : 'Model estimate (Open-Meteo), not a sensor reading · Soil Temp: ${overview.soilTemperatureC != null ? '${overview.soilTemperatureC!.toStringAsFixed(1)}°C' : 'Unavailable'}',
                        style: const TextStyle(color: Colors.white70, fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // 4 Quick Actions (Figma 289:2507)
                Row(
                  children: [
                    _QuickTile(
                      label: 'Irrigation\nSchedule',
                      icon: Icons.calendar_today_outlined,
                      onTap: () => context.push('/neuro-irrigation/schedule', extra: farm.id),
                    ),
                    const SizedBox(width: 8),
                    _QuickTile(
                      label: 'Zone\nControl',
                      icon: Icons.water_drop_outlined,
                      onTap: () => context.push('/neuro-irrigation/zones', extra: overview),
                    ),
                    const SizedBox(width: 8),
                    _QuickTile(
                      label: 'Water\nUsage',
                      icon: Icons.bar_chart_rounded,
                      onTap: () => context.push('/neuro-irrigation/usage', extra: overview),
                    ),
                    const SizedBox(width: 8),
                    _QuickTile(
                      label: 'Irrigation\nSettings',
                      icon: Icons.settings_outlined,
                      onTap: () => context.push('/neuro-irrigation/settings', extra: overview),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Log Irrigation CTA
                ElevatedButton.icon(
                  onPressed: () => _showLogSheet(context, ref, overview),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l10n?.irrigation_log_btn ?? 'Log Irrigation'),
                ),
                const SizedBox(height: AppSpacing.md),

                // Irrigation Recommendations
                SectionCard(
                  backgroundColor: c.primaryTint,
                  borderColor: c.primaryBorder,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.irrigation_recommendation ?? 'Irrigation Recommendation',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(overview.defaultsNotice, style: textTheme.bodySmall),
                      const SizedBox(height: AppSpacing.md),
                      for (final rec in overview.recommendations) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: c.surface,
                            borderRadius: BorderRadius.circular(AppRadii.lg),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  Text(
                                    '${rec.plotName ?? 'Farm'} · ${BackendL10n.cropName(context, rec.crop)}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                  StatusPill(label: BackendL10n.irrigationStatus(context, rec.status)),
                                ],
                              ),
                              if (rec.depthRangeMm != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Suggested depth: ${rec.depthRangeMm} (${rec.source})',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: c.primaryDark,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 4),
                              Text(
                                BackendL10n.irrigationReason(
                                  context,
                                  reasonCode: rec.reasonCode,
                                  reasonParams: rec.reasonParams,
                                  fallback: rec.reason,
                                ),
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // 7-Day Modelled Moisture Trend
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              l10n?.irrigation_moisture_trend ?? 'Moisture Trend (7 Days)',
                              style: textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(width: 6),
                          StatusPill(label: l10n?.irrigationModelEstimate ?? 'Model estimate'),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Model estimate (Open-Meteo), not a sensor reading',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (overview.moistureTrend.isEmpty)
                        Text(
                          l10n?.irrigation_no_trend ?? 'No modelled moisture trend available.',
                          style: textTheme.bodySmall,
                        )
                      else
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: overview.moistureTrend.map((pt) {
                            final barH = (pt.moisturePct.clamp(5, 100) / 100) * 70;
                            return Column(
                              children: [
                                Text(
                                  '${pt.moisturePct.toStringAsFixed(0)}%',
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  width: 24,
                                  height: barH,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  pt.date.length >= 10 ? pt.date.substring(5) : pt.date,
                                  style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.label,
    required this.value,
    required this.source,
    this.smallValue = false,
  });

  final String label;
  final String value;
  final String source;
  final bool smallValue;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10.5)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: AppColors.white,
            fontSize: smallValue ? 12.5 : 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(source, style: const TextStyle(color: Colors.white60, fontSize: 9.5)),
      ],
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: SectionCard(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          child: Column(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
