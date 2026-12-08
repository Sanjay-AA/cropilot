import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_provider.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../models/farm_models.dart';
import '../providers/my_farm_provider.dart';
import '../widgets/my_farm_components.dart';

/// My Farm Overview (Figma node 251:540 & Zone details 251:562).
class MyFarmOverviewScreen extends ConsumerStatefulWidget {
  const MyFarmOverviewScreen({super.key});

  @override
  ConsumerState<MyFarmOverviewScreen> createState() => _MyFarmOverviewScreenState();
}

class _MyFarmOverviewScreenState extends ConsumerState<MyFarmOverviewScreen> {
  String? _selectedPlotId;

  @override
  Widget build(BuildContext context) {
    final farmAsync = ref.watch(myFarmProvider);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => ref.read(myFarmProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            // Top Brand Bar (Figma 251:540)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.eco_rounded, color: context.appColors.primary, size: 22),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('CROPILOT', style: textTheme.titleMedium),
                        Text('Farm Management', style: textTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: Localizations.of<AppLocalizations>(
                            context,
                            AppLocalizations,
                          )?.settingsTitle ??
                          'Settings',
                      onPressed: () => context.push('/settings'),
                      icon: Icon(
                        Icons.settings_outlined,
                        color: context.appColors.textMuted,
                        size: 21,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Sign Out',
                      onPressed: () => ref.read(supabaseClientProvider).auth.signOut(),
                      icon: Icon(
                        Icons.logout_rounded,
                        color: context.appColors.textMuted,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Title Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    Localizations.of<AppLocalizations>(context, AppLocalizations)?.myFarmTitle ??
                        'Your Farm',
                    style: textTheme.headlineMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (farmAsync.value?.primaryFarm != null)
                  ElevatedButton.icon(
                    onPressed: () => context.push(
                      '/my-farm/add-plot',
                      extra: {'farmId': farmAsync.value!.primaryFarm!.id},
                    ),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                    ),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add Plot', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            farmAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
              ),
              error: (err, _) {
                final msg = err is ApiException
                    ? err.message
                    : 'Could not load your farm data (${err.runtimeType}): $err';
                return ErrorRetryCard(
                  message: msg,
                  onRetry: () => ref.read(myFarmProvider.notifier).refresh(),
                );
              },
              data: (state) {
                final farm = state.primaryFarm;
                if (farm == null) {
                  return EmptyFarmCard(
                    onAddFarm: () => context.push('/my-farm/register'),
                  );
                }
                return _buildFarmContent(context, farm, state.plots, textTheme);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFarmContent(
    BuildContext context,
    Farm farm,
    List<Plot> plots,
    TextTheme textTheme,
  ) {
    final selectedPlot = plots.isEmpty
        ? null
        : plots.firstWhere(
            (p) => p.id == _selectedPlotId,
            orElse: () => plots.first,
          );

    final areaText = farm.totalArea != null
        ? '${farm.totalArea} ${farm.areaUnit ?? 'acres'}'
        : 'Area not set';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Registered Farm Card
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      farm.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: context.appColors.textPrimary,
                      ),
                    ),
                  ),
                  const StatusPill(label: 'Registered'),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${farm.location ?? 'Location not set'} · $areaText · ${plots.length} plot(s)',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  TextButton(
                    onPressed: () => context.push('/my-farm/register', extra: farm),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 30),
                    ),
                    child: Text(
                      'Edit Farm Details →',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.appColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Zone / Field Monitoring Card (Figma 251:562)
        if (selectedPlot != null) ...[
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Field Monitoring',
                        style: textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusPill(
                      label: 'No sensors',
                      backgroundColor: context.appColors.surfaceSoft,
                      textColor: context.appColors.textMuted,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: plots.map((p) {
                      final active = p.id == selectedPlot.id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text('${p.name} · ${p.crop}'),
                          selected: active,
                          onSelected: (_) => setState(() => _selectedPlotId = p.id),
                          selectedColor: AppColors.primaryTint,
                          labelStyle: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: active ? AppColors.primary : AppColors.textSecondary,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'No sensors connected to ${selectedPlot.name}. Readings appear only when verified data is available.',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],

        // Your Plots Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Your Plots',
                style: textTheme.titleLarge,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              onPressed: () => context.push(
                '/my-farm/add-plot',
                extra: {'farmId': farm.id},
              ),
              child: const Text(
                '+ Add Plot',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),

        if (plots.isEmpty)
          SectionCard(
            child: Column(
              children: [
                const Text(
                  'No plots added yet',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  'Add your first plot to track crop, area, growth stage, and sowing date.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: () => context.push(
                    '/my-farm/add-plot',
                    extra: {'farmId': farm.id},
                  ),
                  child: const Text('Add First Plot'),
                ),
              ],
            ),
          )
        else
          Column(
            children: plots
                .map(
                  (plot) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PlotListCard(
                      plot: plot,
                      onTap: () => context.push('/my-farm/plot/${plot.id}', extra: plot),
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}
