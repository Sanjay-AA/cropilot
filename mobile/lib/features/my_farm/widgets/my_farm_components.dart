import 'package:flutter/material.dart';

import '../../../core/l10n/backend_l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../models/farm_models.dart';

/// Shared surface card matching Figma My Farm component style (light & dark).
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.backgroundColor,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.xl),
        boxShadow: c.isDark
            ? const []
            : const [
                BoxShadow(
                  color: Color(0x0D0F172A),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: Material(
        color: backgroundColor ?? c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
          side: BorderSide(color: borderColor ?? c.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// Pill badge used for Registered, Growth Stage, and status labels.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.backgroundColor,
    this.textColor,
  });

  final String label;
  final Color? backgroundColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor ?? c.primaryTint,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor ?? c.primary,
        ),
      ),
    );
  }
}

/// Reusable plot row card (Figma 251:581).
class PlotListCard extends StatelessWidget {
  const PlotListCard({
    super.key,
    required this.plot,
    required this.onTap,
  });

  final Plot plot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final cropLabel = BackendL10n.cropName(context, plot.crop);
    final stageLabel = BackendL10n.growthStage(context, plot.growthStage);
    final unit = BackendL10n.areaUnit(context, plot.areaUnit, plot.area);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.xl),
      child: SectionCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: c.primaryTint,
                borderRadius: BorderRadius.circular(AppRadii.lg),
              ),
              child: Icon(
                cropIconFor(plot.crop),
                color: c.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${plot.name} · $cropLabel',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$stageLabel · ${plot.area} $unit',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: c.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            StatusPill(label: stageLabel),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, color: c.textLight),
          ],
        ),
      ),
    );
  }
}

/// Reusable 9-crop selector grid (Figma 265:1244).
class CropPickerGrid extends StatelessWidget {
  const CropPickerGrid({
    super.key,
    required this.selectedCrop,
    required this.onSelect,
  });

  final String selectedCrop;
  final ValueChanged<String> onSelect;

  static const List<String> crops = [
    'Tomato',
    'Green Gram',
    'Black Gram',
    'Maize',
    'Rice',
    'Wheat',
    'Potato',
    'Chilli',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: crops.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.08,
      ),
      itemBuilder: (context, index) {
        final crop = crops[index];
        final isSelected = crop == selectedCrop;
        return InkWell(
          onTap: () => onSelect(crop),
          borderRadius: BorderRadius.circular(AppRadii.lg),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            decoration: BoxDecoration(
              color: isSelected ? c.primaryTint : c.surface,
              borderRadius: BorderRadius.circular(AppRadii.lg),
              border: Border.all(
                color: isSelected ? c.primary : c.borderInput,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  cropIconFor(crop),
                  size: 22,
                  color: isSelected ? c.primary : c.textSecondary,
                ),
                const SizedBox(height: 4),
                Text(
                  BackendL10n.cropName(context, crop),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? c.primary : c.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// First-launch empty state when the user has no registered farm yet.
class EmptyFarmCard extends StatelessWidget {
  const EmptyFarmCard({
    super.key,
    required this.onAddFarm,
  });

  final VoidCallback onAddFarm;

  @override
  Widget build(BuildContext context) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final c = context.appColors;
    return SectionCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: c.primaryTint,
              borderRadius: BorderRadius.circular(AppRadii.xl),
            ),
            child: Icon(Icons.agriculture_rounded, color: c.primary, size: 30),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n?.myFarmEmptyTitle ?? 'No farm registered yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n?.myFarmEmptyBody ??
                'Register your farm and add plots to track crops, growth stages, and field conditions.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: c.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ElevatedButton(
            onPressed: onAddFarm,
            child: Text(l10n?.myFarmAddFarm ?? 'Add your farm'),
          ),
        ],
      ),
    );
  }
}

/// Reusable error state with a Retry button (Rule 2 & 5).
class ErrorRetryCard extends StatelessWidget {
  const ErrorRetryCard({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    return SectionCard(
      backgroundColor: c.errorTint,
      borderColor: c.error.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline_rounded, color: c.error, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: c.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton(
            onPressed: onRetry,
            child: Text(l10n?.retry ?? 'Retry'),
          ),
        ],
      ),
    );
  }
}

IconData cropIconFor(String crop) {
  switch (crop.toLowerCase()) {
    case 'tomato':
      return Icons.local_florist_rounded;
    case 'maize':
    case 'wheat':
    case 'rice':
      return Icons.grass_rounded;
    case 'chilli':
      return Icons.spa_rounded;
    default:
      return Icons.eco_rounded;
  }
}
