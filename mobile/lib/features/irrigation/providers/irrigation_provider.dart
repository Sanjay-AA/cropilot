import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_provider.dart';
import '../../weather/providers/weather_provider.dart';
import '../models/irrigation_models.dart';

class IrrigationOverviewNotifier extends AsyncNotifier<IrrigationOverview> {
  @override
  Future<IrrigationOverview> build() async {
    final farmId = ref.watch(selectedWeatherFarmIdProvider);
    return _fetch(farmId);
  }

  Future<IrrigationOverview> _fetch(String? farmId) async {
    final api = ref.read(apiClientProvider);
    final q = (farmId != null && farmId.isNotEmpty) ? '?farm_id=$farmId' : '';
    final json = await api.getJson('/api/v1/irrigation/overview$q');
    return IrrigationOverview.fromJson(json);
  }

  Future<void> refresh() async {
    final farmId = ref.read(selectedWeatherFarmIdProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(farmId));
  }

  Future<void> createLog({
    required String farmId,
    String? plotId,
    double? litres,
    double? minutes,
    String? method,
    String? note,
  }) async {
    final api = ref.read(apiClientProvider);
    await api.postJson('/api/v1/irrigation/logs', {
      'farm_id': farmId,
      if (plotId != null && plotId.isNotEmpty) 'plot_id': plotId,
      if (litres != null) 'litres': litres,
      if (minutes != null) 'minutes': minutes,
      if (method != null && method.isNotEmpty) 'method': method,
      if (note != null && note.isNotEmpty) 'note': note,
    });
    await refresh();
  }

  Future<void> deleteLog(String logId) async {
    final api = ref.read(apiClientProvider);
    await api.delete('/api/v1/irrigation/logs/$logId');
    await refresh();
  }
}

final irrigationOverviewProvider =
    AsyncNotifierProvider<IrrigationOverviewNotifier, IrrigationOverview>(
  IrrigationOverviewNotifier.new,
);
