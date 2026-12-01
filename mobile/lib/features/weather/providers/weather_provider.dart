import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_provider.dart';
import '../models/weather_models.dart';

class WeatherNotifier extends AsyncNotifier<WeatherPayload> {
  @override
  Future<WeatherPayload> build() async {
    return _fetchWeather();
  }

  Future<WeatherPayload> _fetchWeather() async {
    final api = ref.read(apiClientProvider);
    final json = await api.getJson('/api/v1/weather');
    return WeatherPayload.fromJson(json);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetchWeather);
  }
}

final weatherProvider = AsyncNotifierProvider<WeatherNotifier, WeatherPayload>(
  WeatherNotifier.new,
);

class WeatherAlertsNotifier extends AsyncNotifier<WeatherAlertsPayload> {
  @override
  Future<WeatherAlertsPayload> build() async {
    return _fetchAlerts();
  }

  Future<WeatherAlertsPayload> _fetchAlerts() async {
    final api = ref.read(apiClientProvider);
    final json = await api.getJson('/api/v1/weather/alerts');
    return WeatherAlertsPayload.fromJson(json);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetchAlerts);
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
