import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../my_farm/widgets/my_farm_components.dart';
import '../models/scan_models.dart';
import '../providers/crop_doctor_provider.dart';

/// Crop Doctor main screen (Figma nodes 220:2 and 244:17).
class CropDoctorScreen extends ConsumerStatefulWidget {
  const CropDoctorScreen({super.key});

  @override
  ConsumerState<CropDoctorScreen> createState() => _CropDoctorScreenState();
}

class _CropDoctorScreenState extends ConsumerState<CropDoctorScreen> {
  static const _crops = ['Tomato', 'Potato', 'Maize', 'Rice', 'Wheat', 'General'];
  static const _maxBytes = 5 * 1024 * 1024; // 5 MB

  String _selectedCrop = 'Tomato';
  bool _scanning = false;
  String? _scanError;
  Uint8List? _lastBytes;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickAndScan(ImageSource source) async {
    if (_scanning) return;
    setState(() => _scanError = null);

    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        if (!mounted) return;
        setState(() {
          _scanError = status.isPermanentlyDenied
              ? 'Camera permission is permanently denied. Enable it in app settings.'
              : 'Camera permission is required to take a leaf photo.';
        });
        return;
      }
    }

    final XFile? file = await _picker.pickImage(
      source: source,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 85,
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    if (bytes.length > _maxBytes) {
      if (mounted) {
        setState(() => _scanError = 'Image is larger than 5 MB. Please choose a smaller photo.');
      }
      return;
    }

    await _uploadScan(bytes, file.name.isEmpty ? 'leaf.jpg' : file.name);
  }

  Future<void> _uploadScan(Uint8List bytes, String fileName) async {
    setState(() {
      _scanning = true;
      _scanError = null;
      _lastBytes = bytes;
    });

    try {
      final result = await ref.read(cropDoctorProvider.notifier).scanLeaf(
            crop: _selectedCrop,
            imageBytes: bytes,
            fileName: fileName,
          );
      if (!mounted) return;
      context.push('/crop-doctor/result', extra: {'scan': result, 'bytes': bytes});
    } on ApiException catch (e) {
      if (!mounted) return;
      final friendly = e.code == 'gemini_rate_limit' || e.statusCode == 429
          ? 'AI is busy, try again'
          : e.message;
      setState(() => _scanError = friendly);
    } catch (_) {
      if (mounted) {
        setState(() => _scanError = 'Could not analyze leaf image. Please retry.');
      }
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scansAsync = ref.watch(cropDoctorProvider);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => ref.read(cropDoctorProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            // Header (Figma 220:2)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Crop Doctor', style: textTheme.headlineMedium),
                    Text('AI-powered crop health analysis', style: textTheme.bodySmall),
                  ],
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                  ),
                  child: const Icon(Icons.document_scanner_outlined, color: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Select Your Crop Card
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Select Your Crop', style: textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text('Choose the crop you want to inspect.', style: textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _crops.map((crop) {
                      final active = crop == _selectedCrop;
                      return ChoiceChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (active) ...[
                              const Icon(Icons.check, size: 14, color: AppColors.white),
                              const SizedBox(width: 4),
                            ],
                            Text(crop),
                          ],
                        ),
                        selected: active,
                        showCheckmark: false,
                        onSelected: _scanning ? null : (_) => setState(() => _selectedCrop = crop),
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.bgSoft,
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: active ? AppColors.white : AppColors.textPrimary,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Scan Your Plant Leaf Card (Figma 220:2)
            SectionCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                    ),
                    child: const Icon(Icons.center_focus_strong_outlined, color: AppColors.primary, size: 28),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Scan Your Plant Leaf', style: textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Capture a clear image of the affected leaf for inspection.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (_scanning)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                      child: Column(
                        children: [
                          CircularProgressIndicator(color: AppColors.primary),
                          SizedBox(height: 10),
                          Text(
                            'Analyzing leaf with Gemini Vision...',
                            style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    ElevatedButton.icon(
                      onPressed: () => _pickAndScan(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_outlined, size: 18),
                      label: const Text('Camera · Take a photo'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => _pickAndScan(ImageSource.gallery),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.borderInput),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                        ),
                      ),
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const Text('Gallery · Upload image'),
                    ),
                  ],
                  if (_scanError != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    ErrorRetryCard(
                      message: _scanError!,
                      onRetry: () {
                        if (_lastBytes != null) {
                          _uploadScan(_lastBytes!, 'leaf.jpg');
                        } else {
                          setState(() => _scanError = null);
                        }
                      },
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'For best results, capture the leaf in natural lighting with the affected area clearly visible.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Recent Inspections
            Text('Recent Inspections', style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),

            scansAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
              ),
              error: (err, _) {
                final msg = err is ApiException
                    ? err.message
                    : 'Could not load recent scans (${err.runtimeType}): $err';
                return ErrorRetryCard(
                  message: msg,
                  onRetry: () => ref.read(cropDoctorProvider.notifier).refresh(),
                );
              },
              data: (scans) {
                if (scans.isEmpty) {
                  return SectionCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      children: [
                        const Icon(Icons.history_rounded, color: AppColors.textLight, size: 28),
                        const SizedBox(height: 8),
                        Text('No inspections yet', style: textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Your previous leaf inspections will appear here.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: scans
                      .map((scan) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _RecentScanCard(
                              scan: scan,
                              onTap: () => context.push(
                                '/crop-doctor/result',
                                extra: {'scan': scan},
                              ),
                            ),
                          ))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentScanCard extends StatelessWidget {
  const _RecentScanCard({required this.scan, required this.onTap});

  final ScanResult scan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badgeLabel = scan.isPlantLeaf == false
        ? 'Not a leaf'
        : (scan.imageQuality == 'poor'
            ? 'Retake needed'
            : (scan.possibleIssues.isEmpty ? 'No issues noted' : scan.possibleIssues.first));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.xl),
      child: SectionCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              child: Container(
                width: 48,
                height: 48,
                color: AppColors.primaryTint,
                child: scan.imageUrl != null && scan.imageUrl!.isNotEmpty
                    ? Image.network(
                        scan.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.eco_outlined, color: AppColors.primary),
                      )
                    : const Icon(Icons.eco_outlined, color: AppColors.primary),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${scan.crop} Leaf Scan',
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    badgeLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textLight),
          ],
        ),
      ),
    );
  }
}
