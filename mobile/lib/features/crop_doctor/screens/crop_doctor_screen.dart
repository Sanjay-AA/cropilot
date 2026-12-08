import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/network/api_client.dart';
import '../../../core/l10n/backend_l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Localizations.of<AppLocalizations>(context, AppLocalizations)
                                ?.cropDoctorTitle ??
                            'Crop Doctor',
                        style: textTheme.headlineMedium,
                      ),
                      Text(
                        Localizations.of<AppLocalizations>(context, AppLocalizations)
                                ?.crop_doctor_subtitle_short ??
                            'AI-powered crop health analysis',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: context.appColors.primaryTint,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                  ),
                  child: Icon(
                    Icons.document_scanner_outlined,
                    color: context.appColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Select Your Crop Card
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Localizations.of<AppLocalizations>(context, AppLocalizations)
                            ?.crop_doctor_select_crop ??
                        'Select Your Crop',
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    Localizations.of<AppLocalizations>(context, AppLocalizations)
                            ?.crop_doctor_select_crop_hint ??
                        'Choose the crop you want to inspect.',
                    style: textTheme.bodySmall,
                  ),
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
                              Icon(
                                Icons.check,
                                size: 14,
                                color: context.appColors.isDark
                                    ? const Color(0xFF062111)
                                    : AppColors.white,
                              ),
                              const SizedBox(width: 4),
                            ],
                            Text(BackendL10n.cropName(context, crop)),
                          ],
                        ),
                        selected: active,
                        showCheckmark: false,
                        onSelected: _scanning ? null : (_) => setState(() => _selectedCrop = crop),
                        selectedColor: context.appColors.primary,
                        backgroundColor: context.appColors.surfaceSoft,
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? (context.appColors.isDark
                                  ? const Color(0xFF062111)
                                  : AppColors.white)
                              : context.appColors.textPrimary,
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
                  Text(
                    Localizations.of<AppLocalizations>(context, AppLocalizations)
                            ?.crop_doctor_scan_card_title ??
                        'Scan Your Plant Leaf',
                    style: textTheme.titleLarge,
                  ),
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
                      label: Text(
                        Localizations.of<AppLocalizations>(context, AppLocalizations)
                                ?.crop_doctor_camera_btn ??
                            'Camera · Take a photo',
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => _pickAndScan(ImageSource.gallery),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        foregroundColor: context.appColors.textPrimary,
                        side: BorderSide(color: context.appColors.borderInput),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                        ),
                      ),
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: Text(
                        Localizations.of<AppLocalizations>(context, AppLocalizations)
                                ?.crop_doctor_gallery_btn ??
                            'Gallery · Upload image',
                      ),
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
            Text(
              Localizations.of<AppLocalizations>(context, AppLocalizations)
                      ?.cropDoctorRecentScans ??
                  'Recent Inspections',
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),

            scansAsync.when(
              loading: () => Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator(color: context.appColors.primary)),
              ),
              error: (err, _) {
                final msg = BackendL10n.apiError(context, err);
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
                        Icon(Icons.history_rounded, color: context.appColors.textLight, size: 28),
                        const SizedBox(height: 8),
                        Text(
                          Localizations.of<AppLocalizations>(context, AppLocalizations)
                                  ?.crop_doctor_no_scans_title ??
                              'No inspections yet',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          Localizations.of<AppLocalizations>(context, AppLocalizations)
                                  ?.cropDoctorEmpty ??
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
