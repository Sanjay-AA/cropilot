import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../farmbrain/providers/farmbrain_provider.dart';
import '../../my_farm/widgets/my_farm_components.dart';
import '../models/scan_models.dart';

class ScanResultScreen extends ConsumerWidget {
  const ScanResultScreen({
    super.key,
    required this.scan,
    this.localBytes,
  });

  final ScanResult scan;
  final Uint8List? localBytes;

  String _formatScanDate(String? iso) {
    if (iso == null || iso.isEmpty) return 'recent';
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return iso.length >= 10 ? iso.substring(0, 10) : iso;
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final c = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final notLeafOrPoor = scan.isPlantLeaf == false || scan.imageQuality == 'poor';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.scan_result_title ?? 'Leaf Inspection Result', style: textTheme.titleLarge),
        backgroundColor: c.bgApp,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Photo Preview
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.card),
            child: Container(
              height: 210,
              color: c.surfaceSoft,
              child: _buildPhoto(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Disclaimer & Source Header
          SectionCard(
            backgroundColor: c.primaryTint,
            borderColor: c.primaryBorder,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, color: AppColors.primaryDark, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    scan.disclaimer,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
                StatusPill(label: scan.crop),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          if (notLeafOrPoor) ...[
            SectionCard(
              backgroundColor: const Color(0xFFFFFBEB),
              borderColor: const Color(0xFFFDE68A),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    scan.isPlantLeaf == false
                        ? 'Not a Plant Leaf'
                        : 'Poor Image Quality',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.amber,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Please take a clearer, close-up photo of a single plant leaf in natural daylight.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          if (scan.visibleSymptoms.isNotEmpty) ...[
            _BulletSectionCard(
              title: l10n?.scan_visible_symptoms ?? 'Visible Symptoms',
              items: scan.visibleSymptoms,
              icon: Icons.visibility_outlined,
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          if (scan.possibleIssues.isNotEmpty) ...[
            _BulletSectionCard(
              title: l10n?.scan_possible_issues ?? 'Possible Issues',
              items: scan.possibleIssues,
              icon: Icons.help_outline_rounded,
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          if (scan.generalCareTips.isNotEmpty) ...[
            _BulletSectionCard(
              title: l10n?.scan_general_care_tips ?? 'General Care Tips',
              items: scan.generalCareTips,
              icon: Icons.eco_outlined,
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          if (!notLeafOrPoor) ...[
            _TreatmentOptionsSection(scan: scan),
            const SizedBox(height: AppSpacing.md),
          ],

          if (scan.seeExpert) ...[
            SectionCard(
              backgroundColor: const Color(0xFFFFFBEB),
              borderColor: const Color(0xFFFDE68A),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.support_agent_rounded, color: AppColors.amber, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Consult Local Expert',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.amber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    scan.seeExpertReason ??
                        'If it spreads quickly or the treatment doesn\'t help in a week, contact your local KVK or agriculture officer.',
                    style: const TextStyle(fontSize: 12.5, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ] else ...[
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(
                'If it spreads quickly or the treatment doesn\'t help in a week, contact your local KVK or agriculture officer.',
                style: textTheme.bodySmall,
              ),
            ),
          ],

          ElevatedButton.icon(
            onPressed: () {
              ref.read(farmBrainProvider.notifier).attachScanContext(
                    scanId: scan.id,
                    scanDate: _formatScanDate(scan.createdAt),
                    prefillMessage: 'What does this result mean for my ${scan.crop}?',
                  );
              ref.read(shellTabIndexProvider.notifier).setTab(2);
              context.go('/home');
            },
            icon: const Icon(Icons.auto_awesome_outlined, size: 18),
            label: Text(l10n?.scan_ask_farmbrain ?? 'Ask FarmBrain about this scan'),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.document_scanner_outlined, size: 18),
            label: Text(l10n?.cropDoctorScanAnother ?? 'Scan another leaf'),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoto() {
    if (localBytes != null) {
      return Image.memory(localBytes!, fit: BoxFit.cover, width: double.infinity);
    }
    if (scan.imageUrl != null && scan.imageUrl!.isNotEmpty) {
      return Image.network(
        scan.imageUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (_, _, _) => const Center(
          child: Icon(Icons.broken_image_outlined, size: 40, color: AppColors.textLight),
        ),
      );
    }
    return const Center(
      child: Icon(Icons.eco_outlined, size: 42, color: AppColors.textLight),
    );
  }
}

class _BulletSectionCard extends StatelessWidget {
  const _BulletSectionCard({
    required this.title,
    required this.items,
    required this.icon,
  });

  final String title;
  final List<String> items;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: context.appColors.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: 10),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  ', style: TextStyle(fontWeight: FontWeight.w700)),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: AppColors.textSecondary,
                      ),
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

class _TreatmentOptionsSection extends StatefulWidget {
  const _TreatmentOptionsSection({required this.scan});

  final ScanResult scan;

  @override
  State<_TreatmentOptionsSection> createState() => _TreatmentOptionsSectionState();
}

class _TreatmentOptionsSectionState extends State<_TreatmentOptionsSection> {
  int _selectedTab = 0; // 0: Natural, 1: Nutrient, 2: Chemical

  static const _tabs = ['Natural', 'Nutrient', 'Chemical'];

  static const _defaultSafetyBox = [
    'Read the product label first — the label overrides this guidance.',
    'Wear gloves and a mask when spraying.',
    'Keep products away from children and food.',
    'Never mix products unless the label allows it.',
    'Use only products registered for the crop.',
  ];

  @override
  Widget build(BuildContext context) {
    final opts = widget.scan.treatmentOptions;
    final currentList = switch (_selectedTab) {
      0 => opts.natural,
      1 => opts.nutrient,
      _ => opts.chemical,
    };
    final safetyRules =
        widget.scan.safetyBox.isNotEmpty ? widget.scan.safetyBox : _defaultSafetyBox;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.medical_services_outlined, size: 18, color: context.appColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  Localizations.of<AppLocalizations>(context, AppLocalizations)
                          ?.scan_treatment_options ??
                      'Treatment Options',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          if (widget.scan.hasPendingReview) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: context.appColors.isDark
                    ? const Color(0xFF33270B)
                    : const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(
                  color: context.appColors.isDark
                      ? const Color(0xFFB45309)
                      : const Color(0xFFFDE68A),
                ),
              ),
              child: Text(
                Localizations.of<AppLocalizations>(context, AppLocalizations)
                        ?.scan_pending_review_banner ??
                    'Reference guidance, review status: pending expert review',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: context.appColors.amber,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],

          // Natural / Nutrient / Chemical tabs
          Row(
            children: List.generate(_tabs.length, (i) {
              final active = _selectedTab == i;
              final count = switch (i) {
                0 => opts.natural.length,
                1 => opts.nutrient.length,
                _ => opts.chemical.length,
              };
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i < 2 ? 6 : 0),
                  child: ChoiceChip(
                    label: Text('${_tabs[i]} ($count)'),
                    selected: active,
                    onSelected: (_) => setState(() => _selectedTab = i),
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: active ? AppColors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.sm),

          if (_selectedTab == 1)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Note: The right nutrient dose depends on a soil test.',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
              ),
            ),

          if (currentList.isEmpty) ...[
            Text(
              widget.scan.treatmentMessage ??
                  'No verified treatment guidance for this yet. Read the product label.',
              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
            if (widget.scan.generalCareFallback.isNotEmpty) ...[
              const SizedBox(height: 8),
              for (final step in widget.scan.generalCareFallback)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('•  $step', style: const TextStyle(fontSize: 12)),
                ),
            ],
          ] else ...[
            for (final item in currentList) _TreatmentCard(item: item),
          ],

          const SizedBox(height: AppSpacing.sm),
          // Fixed Safety Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(color: const Color(0xFFFECACA)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Safety Reminders',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.error,
                  ),
                ),
                const SizedBox(height: 4),
                for (final rule in safetyRules)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      '• $rule',
                      style: const TextStyle(fontSize: 11, color: AppColors.textPrimary),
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

class _TreatmentCard extends StatelessWidget {
  const _TreatmentCard({required this.item});

  final TreatmentGuideline item;

  @override
  Widget build(BuildContext context) {
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final c = context.appColors;
    final phiText = item.preHarvestIntervalDays != null
        ? '${item.preHarvestIntervalDays} days'
        : 'See product label';
    final sourceText = item.sourceYear != null
        ? '${item.sourceName} (${item.sourceYear})'
        : item.sourceName;
    final translationBadge = switch (item.translationStatus) {
      'pending_review' => l10n?.treatment_translation_pending ?? 'Translation pending review',
      'english_only' => l10n?.treatment_english_only ?? 'English only',
      _ => null,
    };

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surfaceSoft,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                item.productOrMethod,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              if (translationBadge != null)
                StatusPill(
                  label: translationBadge,
                  backgroundColor: c.isDark
                      ? const Color(0xFF33270B)
                      : const Color(0xFFFFFBEB),
                  textColor: c.amber,
                ),
            ],
          ),
          if (item.activeIngredient != null && item.activeIngredient!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              'Active: ${item.activeIngredient}',
              style: TextStyle(fontSize: 11, color: c.textMuted),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            l10n?.scan_usage_label(item.usageAmountText) ?? 'Usage: ${item.usageAmountText}',
            style: TextStyle(fontSize: 12, color: c.textPrimary),
          ),
          const SizedBox(height: 3),
          Text(
            l10n?.scan_frequency_label(item.applicationFrequency) ??
                'Frequency: ${item.applicationFrequency}',
            style: TextStyle(fontSize: 12, color: c.textPrimary),
          ),
          const SizedBox(height: 3),
          Text(
            l10n?.scan_phi_label(phiText) ?? 'Pre-harvest interval: $phiText',
            style: TextStyle(fontSize: 12, color: c.textPrimary),
          ),
          const SizedBox(height: 3),
          Text(
            'Safety: ${item.safetyNotes}',
            style: TextStyle(fontSize: 11.5, color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            'Source: $sourceText',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}
