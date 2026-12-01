import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/farm_models.dart';

/// Shared white card matching Figma My Farm component style.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.backgroundColor = AppColors.white,
    this.borderColor = AppColors.border,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D0F172A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: padding,
      child: child,
    );
  }
}

/// Pill badge used for Registered, Growth Stage, and status labels.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.backgroundColor = AppColors.primaryTint,
    this.textColor = AppColors.primary,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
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
    final unit = plot.areaUnit ?? 'acres';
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
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(AppRadii.lg),
              ),
              child: Icon(
                cropIconFor(plot.crop),
                color: AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${plot.name} · ${plot.crop}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${plot.growthStage} · ${plot.area} $unit',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            StatusPill(label: plot.growthStage),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textLight),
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
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: crops.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.25,
      ),
      itemBuilder: (context, index) {
        final crop = crops[index];
        final isSelected = crop == selectedCrop;
        return InkWell(
          onTap: () => onSelect(crop),
          borderRadius: BorderRadius.circular(AppRadii.lg),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryTint : AppColors.white,
              borderRadius: BorderRadius.circular(AppRadii.lg),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.borderInput,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  cropIconFor(crop),
                  size: 22,
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                ),
                const SizedBox(height: 6),
                Text(
                  crop,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? AppColors.primary : AppColors.textPrimary,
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
    return SectionCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(AppRadii.xl),
            ),
            child: const Icon(Icons.agriculture_rounded, color: AppColors.primary, size: 30),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'No farm registered yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Register your farm and add plots to track crops, growth stages, and field conditions.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: AppColors.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ElevatedButton(
            onPressed: onAddFarm,
            child: const Text('Add your farm'),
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
    return SectionCard(
      backgroundColor: AppColors.errorTint,
      borderColor: const Color(0xFFFECACA),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Retry'),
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
