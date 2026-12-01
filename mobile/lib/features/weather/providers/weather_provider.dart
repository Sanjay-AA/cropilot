import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_provider.dart';
import '../models/weather_models.dart';

class SelectedWeatherFarmNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? farmId) {
    state = farmId;
  }
}

final selectedWeatherFarmIdProvider =
    NotifierProvider<SelectedWeatherFarmNotifier, String?>(
  SelectedWeatherFarmNotifier.new,
);

class WeatherNotifier extends AsyncNotifier<WeatherPayload> {
  @override
  Future<WeatherPayload> build() async {
    final farmId = ref.watch(selectedWeatherFarmIdProvider);
    return _fetchWeather(farmId);
  }

  Future<WeatherPayload> _fetchWeather(String? farmId) async {
    final api = ref.read(apiClientProvider);
    final query = (farmId != null && farmId.isNotEmpty) ? '?farm_id=$farmId' : '';
    final json = await api.getJson('/api/v1/weather$query');
    return WeatherPayload.fromJson(json);
  }

  Future<void> refresh() async {
    final farmId = ref.read(selectedWeatherFarmIdProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchWeather(farmId));
  }
}

final weatherProvider = AsyncNotifierProvider<WeatherNotifier, WeatherPayload>(
  WeatherNotifier.new,
);

class WeatherAlertsNotifier extends AsyncNotifier<WeatherAlertsPayload> {
  @override
  Future<WeatherAlertsPayload> build() async {
    final farmId = ref.watch(selectedWeatherFarmIdProvider);
    return _fetchAlerts(farmId);
  }

  Future<WeatherAlertsPayload> _fetchAlerts(String? farmId) async {
    final api = ref.read(apiClientProvider);
    final query = (farmId != null && farmId.isNotEmpty) ? '?farm_id=$farmId' : '';
    final json = await api.getJson('/api/v1/weather/alerts$query');
    return WeatherAlertsPayload.fromJson(json);
  }

  Future<void> refresh() async {
    final farmId = ref.read(selectedWeatherFarmIdProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchAlerts(farmId));
  }

  Future<void> dismissAlert(String alertKey) async {
    final api = ref.read(apiClientProvider);
    await api.postJson('/api/v1/weather/alerts/$alertKey/dismiss', {});
    final current = state.value;
    if (current != null) {
      state = AsyncData(
        WeatherAlertsPayload(
          source: current.source,
          stale: current.stale,
          thresholdNotice: current.thresholdNotice,
          alerts: current.alerts.where((a) => a.alertKey != alertKey).toList(),
        ),
      );
    }
  }
}

final weatherAlertsProvider =
    AsyncNotifierProvider<WeatherAlertsNotifier, WeatherAlertsPayload>(
  WeatherAlertsNotifier.new,
);
