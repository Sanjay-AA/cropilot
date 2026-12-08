import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/login_screen.dart';
import '../../features/auth/signup_screen.dart';
import '../../features/crop_doctor/models/scan_models.dart';
import '../../features/crop_doctor/screens/scan_result_screen.dart';
import '../../features/irrigation/models/irrigation_models.dart';
import '../../features/irrigation/screens/irrigation_subscreens.dart';
import '../../features/irrigation/screens/neuro_irrigation_screen.dart';
import '../../features/my_farm/models/farm_models.dart';
import '../../features/my_farm/screens/activity_history_screen.dart';
import '../../features/my_farm/screens/add_plot_screen.dart';
import '../../features/my_farm/screens/farm_registration_screen.dart';
import '../../features/my_farm/screens/plot_details_screen.dart';
import '../../features/settings/screens/language_picker_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/shell/main_shell_screen.dart';
import '../../features/weather/models/weather_models.dart';
import '../../features/weather/screens/climate_shield_screen.dart';
import '../../features/weather/screens/full_forecast_screen.dart';
import '../../features/weather/screens/notifications_screen.dart';
import '../auth/auth_provider.dart';
import '../auth/demo_provider.dart';
import '../preferences/app_preferences_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  final isDemo = ref.watch(demoProvider.select((s) => s.isDemo));
  final hasSelectedLang = ref.watch(
    appPreferencesProvider.select((s) => s.hasSelectedLanguage),
  );
  final refreshNotifier = AuthRouterNotifier(supabase);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final isLoggedIn = supabase.auth.currentSession != null || isDemo;
      final location = state.matchedLocation;
      final isLangPicker = location == '/language-picker';
      final isAuthRoute = location == '/login' || location == '/signup';

      if (!isLoggedIn && !hasSelectedLang && !isLangPicker) {
        return '/language-picker';
      }
      if (!isLoggedIn && !isAuthRoute && !isLangPicker) {
        return '/login';
      }
      if (isLoggedIn && (isAuthRoute || isLangPicker)) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/language-picker',
        builder: (context, state) => const LanguagePickerScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const MainShellScreen(),
      ),
      GoRoute(
        path: '/my-farm/register',
        builder: (context, state) {
          final farm = state.extra is Farm ? state.extra as Farm : null;
          return FarmRegistrationScreen(existingFarm: farm);
        },
      ),
      GoRoute(
        path: '/my-farm/add-plot',
        builder: (context, state) {
          final extra = state.extra is Map<String, dynamic>
              ? state.extra as Map<String, dynamic>
              : const <String, dynamic>{};
          final farmId = extra['farmId'] is String ? extra['farmId'] as String : '';
          final plot = extra['plot'] is Plot ? extra['plot'] as Plot : null;
          return AddPlotScreen(farmId: farmId, existingPlot: plot);
        },
      ),
      GoRoute(
        path: '/my-farm/plot/:plotId',
        builder: (context, state) {
          final plotId = state.pathParameters['plotId'] ?? '';
          final plot = state.extra is Plot ? state.extra as Plot : null;
          return PlotDetailsScreen(plotId: plotId, initialPlot: plot);
        },
      ),
      GoRoute(
        path: '/my-farm/plot/:plotId/activities',
        builder: (context, state) {
          final plot = state.extra is Plot ? state.extra as Plot : null;
          return ActivityHistoryScreen(plot: plot);
        },
      ),
      GoRoute(
        path: '/crop-doctor/result',
        builder: (context, state) {
          final extra = state.extra is Map<String, dynamic>
              ? state.extra as Map<String, dynamic>
              : const <String, dynamic>{};
          final scan = extra['scan'] is ScanResult
              ? extra['scan'] as ScanResult
              : const ScanResult(id: '', crop: 'General');
          final bytes = extra['bytes'] is Uint8List ? extra['bytes'] as Uint8List : null;
          return ScanResultScreen(scan: scan, localBytes: bytes);
        },
      ),
      GoRoute(
        path: '/climate-shield',
        builder: (context, state) => const ClimateShieldScreen(),
      ),
      GoRoute(
        path: '/climate-shield/forecast',
        builder: (context, state) {
          final weather = state.extra is WeatherPayload
              ? state.extra as WeatherPayload
              : const WeatherPayload(
                  hasFarm: false,
                  hasCoordinates: false,
                  source: 'unavailable',
                  stale: false,
                );
          return FullForecastScreen(weather: weather);
        },
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/neuro-irrigation',
        builder: (context, state) => const NeuroIrrigationScreen(),
      ),
      GoRoute(
        path: '/neuro-irrigation/schedule',
        builder: (context, state) {
          final farmId = state.extra is String ? state.extra as String : '';
          return IrrigationScheduleScreen(farmId: farmId);
        },
      ),
      GoRoute(
        path: '/neuro-irrigation/zones',
        builder: (context, state) {
          final overview = state.extra as IrrigationOverview;
          return ZoneControlScreen(overview: overview);
        },
      ),
      GoRoute(
        path: '/neuro-irrigation/usage',
        builder: (context, state) {
          final overview = state.extra as IrrigationOverview;
          return WaterUsageScreen(overview: overview);
        },
      ),
      GoRoute(
        path: '/neuro-irrigation/settings',
        builder: (context, state) {
          final overview = state.extra as IrrigationOverview;
          return IrrigationSettingsScreen(overview: overview);
        },
      ),
    ],
  );
});
