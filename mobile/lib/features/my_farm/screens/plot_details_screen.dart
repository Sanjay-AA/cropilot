import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../models/farm_models.dart';
import '../providers/my_farm_provider.dart';
import '../widgets/my_farm_components.dart';

/// Plot Details screen (Figma node 266:2315 & Zone details 251:562).
class PlotDetailsScreen extends ConsumerStatefulWidget {
  const PlotDetailsScreen({super.key, required this.plotId, this.initialPlot});

  final String plotId;
  final Plot? initialPlot;

  @override
  ConsumerState<PlotDetailsScreen> createState() => _PlotDetailsScreenState();
}

class _PlotDetailsScreenState extends ConsumerState<PlotDetailsScreen> {
  bool _deleting = false;
  String? _error;

  Future<void> _confirmDelete(Plot plot) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Plot?'),
        content: Text('Are you sure you want to delete "${plot.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() {
      _deleting = true;
      _error = null;
    });
    try {
      await ref.read(myFarmProvider.notifier).deletePlot(plot.id);
      if (!mounted) return;
      context.go('/home');
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Failed to delete plot.');
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final farmState = ref.watch(myFarmProvider).value;
    final plot = farmState?.plots.where((p) => p.id == widget.plotId).firstOrNull ??
        widget.initialPlot;
    final textTheme = Theme.of(context).textTheme;

    if (plot == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Plot Details')),
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ErrorRetryCard(
            message: 'Plot not found.',
            onRetry: () => context.go('/home'),
          ),
        ),
      );
    }

    final unit = plot.areaUnit ?? 'acres';

    return Scaffold(
      appBar: AppBar(
        title: Text('Plot Details', style: textTheme.titleLarge),
        backgroundColor: AppColors.bgApp,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _deleting
                ? null
                : () => context.push(
                      '/my-farm/add-plot',
                      extra: {'farmId': plot.farmId, 'plot': plot},
                    ),
            child: const Text(
              'Edit Plot',
              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text('${plot.name} · ${plot.crop} · ${plot.area} $unit', style: textTheme.bodySmall),
          const SizedBox(height: AppSpacing.md),

          // Overview / Activity History Tab Switcher (Figma 266:2315)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.bgSoft,
              borderRadius: BorderRadius.circular(AppRadii.lg),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Text(
                      'Overview',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => context.push('/my-farm/plot/${plot.id}/activities', extra: plot),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Activity History',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          if (_error != null) ...[
            ErrorRetryCard(message: _error!, onRetry: () => _confirmDelete(plot)),
            const SizedBox(height: AppSpacing.md),
          ],

          // Crop Summary Card
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primaryTint,
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                      ),
                      child: Icon(cropIconFor(plot.crop), color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(plot.name, style: textTheme.titleLarge),
                          Text(plot.crop, style: textTheme.bodySmall),
                        ],
                      ),
                    ),
                    StatusPill(label: plot.growthStage),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                const Divider(color: AppColors.border),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _MetricColumn(
                        label: 'SOWN',
                        value: plot.sowingDate ?? 'Not set',
                      ),
                    ),
                    Expanded(
                      child: _MetricColumn(
                        label: 'AREA',
                        value: '${plot.area} $unit',
                      ),
                    ),
                    Expanded(
                      child: _MetricColumn(
                        label: 'STAGE',
                        value: plot.growthStage,
                        highlight: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Environmental Readings (Figma 251:562 - never fabricate sensor readings!)
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Environmental Readings', style: textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'No sensors connected to this plot. Readings appear only when verified data is available.',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          OutlinedButton.icon(
            onPressed: _deleting ? null : () => _confirmDelete(plot),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              foregroundColor: AppColors.error,
              side: const BorderSide(color: Color(0xFFFECACA)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.lg),
              ),
            ),
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            label: Text(_deleting ? 'Deleting...' : 'Delete Plot'),
          ),
        ],
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: highlight ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
