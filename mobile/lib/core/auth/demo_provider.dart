import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/crop_doctor/providers/crop_doctor_provider.dart';
import '../../features/farmbrain/providers/farmbrain_provider.dart';
import '../../features/irrigation/providers/irrigation_provider.dart';
import '../../features/my_farm/providers/my_farm_provider.dart';
import '../../features/weather/providers/weather_provider.dart';
import '../network/api_client.dart';
import 'auth_provider.dart';

class DemoState {
  const DemoState({
    this.isDemo = false,
    this.accessToken,
    this.scenario = 'normal',
    this.isBusy = false,
    this.errorMessage,
  });

  final bool isDemo;
  final String? accessToken;
  final String scenario;
  final bool isBusy;
  final String? errorMessage;

  DemoState copyWith({
    bool? isDemo,
    String? accessToken,
    String? scenario,
    bool? isBusy,
    String? errorMessage,
    bool clearToken = false,
    bool clearError = false,
  }) {
    return DemoState(
      isDemo: isDemo ?? this.isDemo,
      accessToken: clearToken ? null : (accessToken ?? this.accessToken),
      scenario: scenario ?? this.scenario,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class DemoNotifier extends Notifier<DemoState> {
  @override
  DemoState build() => const DemoState();

  void _invalidateAllFeatureProviders() {
    ref.invalidate(myFarmProvider);
    ref.invalidate(weatherProvider);
    ref.invalidate(weatherAlertsProvider);
    ref.invalidate(irrigationOverviewProvider);
    ref.invalidate(cropDoctorProvider);
    ref.invalidate(farmBrainProvider);
    ref.invalidate(shellTabIndexProvider);
  }

  Future<bool> enterDemo() async {
    state = state.copyWith(isBusy: true, clearError: true);
    final Map<String, dynamic> json;
    try {
      final api = ref.read(apiClientProvider);
      json = await api.postJson(
        '/api/v1/demo/start',
        const {},
        timeoutOverride: const Duration(seconds: 35),
      );
    } on ApiException catch (e) {
      state = state.copyWith(isBusy: false, errorMessage: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: 'Unable to start demo mode: $e',
      );
      return false;
    }

    final token = asNullableString(json['access_token']);
    final scenario = asNullableString(json['scenario']) ?? 'normal';
    if (token == null || token.isEmpty) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: 'Demo session did not return a valid token.',
      );
      return false;
    }
    state = DemoState(
      isDemo: true,
      accessToken: token,
      scenario: scenario,
      isBusy: false,
    );
    _invalidateAllFeatureProviders();
    return true;
  }

  Future<void> setScenario(String scenario) async {
    if (!state.isDemo || state.isBusy) return;
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final api = ref.read(apiClientProvider);
      final json = await api.postJson('/api/v1/demo/scenario', {'scenario': scenario});
      final updated = asNullableString(json['scenario']) ?? scenario;
      state = state.copyWith(scenario: updated, isBusy: false);
      ref.invalidate(weatherProvider);
      ref.invalidate(weatherAlertsProvider);
      ref.invalidate(irrigationOverviewProvider);
    } catch (_) {
      state = state.copyWith(isBusy: false, errorMessage: 'Could not switch demo scenario.');
    }
  }

  Future<void> resetDemo() async {
    if (!state.isDemo || state.isBusy) return;
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final api = ref.read(apiClientProvider);
      await api.postJson('/api/v1/demo/reset', const {});
      state = state.copyWith(scenario: 'normal', isBusy: false);
      _invalidateAllFeatureProviders();
    } catch (_) {
      state = state.copyWith(isBusy: false, errorMessage: 'Could not reset demo data.');
    }
  }

  void exitDemo() {
    state = const DemoState();
    _invalidateAllFeatureProviders();
  }
}

final demoProvider = NotifierProvider<DemoNotifier, DemoState>(DemoNotifier.new);
