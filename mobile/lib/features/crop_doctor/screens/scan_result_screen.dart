import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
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
    final textTheme = Theme.of(context).textTheme;
    final notLeafOrPoor = scan.isPlantLeaf == false || scan.imageQuality == 'poor';

    return Scaffold(
      appBar: AppBar(
        title: Text('Leaf Inspection Result', style: textTheme.titleLarge),
        backgroundColor: AppColors.bgApp,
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
              color: AppColors.bgSoft,
              child: _buildPhoto(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Disclaimer & Source Header
          SectionCard(
            backgroundColor: AppColors.primaryTint,
            borderColor: AppColors.primaryBorder,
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
              title: 'Visible Symptoms',
              items: scan.visibleSymptoms,
              icon: Icons.visibility_outlined,
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          if (scan.possibleIssues.isNotEmpty) ...[
            _BulletSectionCard(
              title: 'Possible Issues',
              items: scan.possibleIssues,
              icon: Icons.help_outline_rounded,
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          if (scan.generalCareTips.isNotEmpty) ...[
            _BulletSectionCard(
              title: 'General Care Tips',
              items: scan.generalCareTips,
              icon: Icons.eco_outlined,
            ),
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
                        'Visit your local Krishi Vigyan Kendra (KVK) or agriculture officer for confirmed diagnosis and treatment.',
                    style: const TextStyle(fontSize: 12.5, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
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
            label: const Text('Ask FarmBrain about this scan'),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.document_scanner_outlined, size: 18),
            label: const Text('Scan another leaf'),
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
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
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
