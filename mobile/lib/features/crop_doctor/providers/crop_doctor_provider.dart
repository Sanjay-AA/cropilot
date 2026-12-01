import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_provider.dart';
import '../models/scan_models.dart';

class CropDoctorNotifier extends AsyncNotifier<List<ScanResult>> {
  @override
  Future<List<ScanResult>> build() async {
    return _fetchScans();
  }

  Future<List<ScanResult>> _fetchScans() async {
    final api = ref.read(apiClientProvider);
    final rows = await api.getJsonList('/api/v1/crop-doctor/scans');
    return rows.map(ScanResult.fromJson).where((s) => s.id.isNotEmpty).toList();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetchScans);
  }

  Future<ScanResult> scanLeaf({
    required String crop,
    required List<int> imageBytes,
    required String fileName,
  }) async {
    final api = ref.read(apiClientProvider);
    final json = await api.postMultipart(
      '/api/v1/crop-doctor/scan',
      fields: {'crop': crop},
      fileField: 'image',
      fileBytes: imageBytes,
      fileName: fileName,
      timeout: const Duration(seconds: 30),
    );
    final result = ScanResult.fromJson(json);
    final current = state.value ?? const <ScanResult>[];
    state = AsyncData([result, ...current]);
    return result;
  }
}

final cropDoctorProvider = AsyncNotifierProvider<CropDoctorNotifier, List<ScanResult>>(
  CropDoctorNotifier.new,
);
