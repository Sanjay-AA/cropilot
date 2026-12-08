import 'dart:convert';

import 'package:cropilot/core/auth/auth_provider.dart';
import 'package:cropilot/core/l10n/backend_l10n.dart';
import 'package:cropilot/core/l10n/formatters.dart';
import 'package:cropilot/core/l10n/pseudo_localizations.dart';
import 'package:cropilot/core/network/api_client.dart';
import 'package:cropilot/core/preferences/app_preferences_provider.dart';
import 'package:cropilot/core/theme/app_theme.dart';
import 'package:cropilot/features/crop_doctor/models/scan_models.dart';
import 'package:cropilot/features/crop_doctor/screens/crop_doctor_screen.dart';
import 'package:cropilot/features/crop_doctor/screens/scan_result_screen.dart';
import 'package:cropilot/features/farmbrain/screens/farmbrain_screen.dart';
import 'package:cropilot/features/irrigation/screens/neuro_irrigation_screen.dart';
import 'package:cropilot/features/my_farm/screens/add_plot_screen.dart';
import 'package:cropilot/features/my_farm/screens/my_farm_overview_screen.dart';
import 'package:cropilot/features/settings/screens/language_picker_screen.dart';
import 'package:cropilot/features/settings/screens/settings_screen.dart';
import 'package:cropilot/features/weather/screens/climate_shield_screen.dart';
import 'package:cropilot/features/weather/screens/home_screen.dart';
import 'package:cropilot/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeGoTrueClient extends Fake implements GoTrueClient {
  @override
  User? get currentUser => const User(
        id: 'u-1',
        appMetadata: {},
        userMetadata: {'full_name': 'Karthik Farmer'},
        aud: 'authenticated',
        createdAt: '2026-01-01T00:00:00Z',
        email: 'karthik@cropilot.in',
      );

  @override
  Session? get currentSession => null;
}

class _FakeSupabaseClient extends Fake implements SupabaseClient {
  final _auth = _FakeGoTrueClient();

  @override
  GoTrueClient get auth => _auth;
}

MockClient _buildMockHttp() {
  return MockClient((request) async {
    final p = request.url.path;
    if (p == '/farms') {
      return http.Response(
        jsonEncode([
          {
            'id': 'f-1',
            'user_id': 'u-1',
            'name': 'Cauvery Green Farm',
            'location': 'Erode, Tamil Nadu',
            'latitude': 11.34,
            'longitude': 77.72,
            'total_area': 4.5,
            'area_unit': 'acres',
          }
        ]),
        200,
      );
    }
    if (p == '/plots') {
      return http.Response(
        jsonEncode([
          {
            'id': 'p-1',
            'user_id': 'u-1',
            'farm_id': 'f-1',
            'name': 'North Plot',
            'crop': 'Tomato',
            'area': 2.0,
            'area_unit': 'acres',
            'growth_stage': 'Flowering',
            'sowing_date': '2026-10-26',
          }
        ]),
        200,
      );
    }
    if (p == '/api/v1/weather') {
      return http.Response(
        jsonEncode({
          'has_farm': true,
          'has_coordinates': true,
          'source': 'live',
          'stale': false,
          'fetched_at': '2026-12-08T08:00:00Z',
          'current': {
            'temperature_c': 30.5,
            'humidity_pct': 62.0,
            'precipitation_mm': 0.0,
            'wind_speed_kmh': 10.0,
            'condition': 'Partly Cloudy',
            'is_day': true,
          },
          'daily': [],
          'hourly': [],
        }),
        200,
      );
    }
    if (p == '/api/v1/weather/alerts') {
      return http.Response(jsonEncode({'alerts': []}), 200);
    }
    if (p == '/api/v1/crop-doctor/scans') {
      return http.Response(jsonEncode([]), 200);
    }
    if (p == '/api/v1/farmbrain/messages') {
      return http.Response(jsonEncode([]), 200);
    }
    if (p == '/api/v1/irrigation/overview') {
      return http.Response(
        jsonEncode({
          'has_farm': true,
          'farm': {
            'id': 'f-1',
            'user_id': 'u-1',
            'name': 'Cauvery Green Farm',
            'location': 'Erode, Tamil Nadu',
            'total_area': 4.5,
            'area_unit': 'acres',
          },
          'soil_moisture_pct': 46.0,
          'soil_temperature_c': 28.5,
          'soil_source': 'Model estimate',
          'defaults_notice': 'Model estimate using loam defaults',
          'log_summary': {'water_today_litres': 2500.0},
          'recommendations': [
            {
              'plot_id': 'p-1',
              'plot_name': 'North Plot',
              'crop': 'Tomato',
              'status': 'irrigate_today',
              'depth_range_mm': '18-24 mm',
              'source': 'fao56_estimate',
              'reason': 'Flowering stage with dry soil.',
            }
          ],
          'moisture_trend': [
            {'date': '2026-12-02', 'moisture_pct': 52.0},
            {'date': '2026-12-03', 'moisture_pct': 49.0},
            {'date': '2026-12-04', 'moisture_pct': 46.0},
          ],
        }),
        200,
      );
    }
    return http.Response(jsonEncode({}), 200);
  });
}

Widget _wrapApp({
  required SharedPreferences prefs,
  required Widget home,
  double textScale = 1.0,
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      supabaseClientProvider.overrideWithValue(_FakeSupabaseClient()),
      apiClientProvider.overrideWithValue(
        ApiClient(
          baseUrl: 'https://api.example.com',
          getAccessToken: () => 'jwt',
          httpClient: _buildMockHttp(),
        ),
      ),
    ],
    child: Consumer(
      builder: (context, ref, _) {
        final appPrefs = ref.watch(appPreferencesProvider);
        final locale = appPrefs.locale;
        return MaterialApp(
          key: ValueKey('test_${locale.languageCode}_${appPrefs.pseudoLanguageEnabled}'),
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            if (appPrefs.pseudoLanguageEnabled)
              PseudoAppLocalizations.delegate
            else
              AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.lightFor(locale),
          darkTheme: AppTheme.darkFor(locale),
          themeMode: appPrefs.themeMode,
          builder: (ctx, child) => MediaQuery(
            data: MediaQuery.of(ctx).copyWith(
              textScaler: TextScaler.linear(textScale),
            ),
            child: child ?? const SizedBox.shrink(),
          ),
          home: home,
        );
      },
    ),
  );
}

void main() {
  testWidgets('LanguagePickerScreen shows all 3 scripts and persists choice', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(_wrapApp(prefs: prefs, home: const LanguagePickerScreen()));
    await tester.pumpAndSettle();

    expect(find.text('தமிழ்'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('हिन्दी'), findsOneWidget);

    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();

    expect(find.text('உங்கள் மொழியைத் தேர்ந்தெடுக்கவும்'), findsOneWidget);
    expect(prefs.getString('preferred_language'), 'ta');
  });

  testWidgets('SettingsScreen switches language, theme mode, and pseudo-language', (tester) async {
    SharedPreferences.setMockInitialValues({'preferred_language': 'en', 'theme_mode': 'light'});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(_wrapApp(prefs: prefs, home: const SettingsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);

    // Switch to Hindi
    await tester.tap(find.text('हिन्दी'));
    await tester.pumpAndSettle();
    expect(find.text('सेटिंग्स'), findsOneWidget);
    expect(prefs.getString('preferred_language'), 'hi');

    // Switch to Dark mode
    await tester.tap(find.text('डार्क'));
    await tester.pumpAndSettle();
    expect(prefs.getString('theme_mode'), 'dark');
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    final ctx = tester.element(find.byWidget(scaffold));
    expect(Theme.of(ctx).brightness, Brightness.dark);

    // Enable pseudo-language
    final pseudoTile = find.byKey(const Key('pseudo_language_switch'));
    await tester.scrollUntilVisible(pseudoTile, 200);
    await tester.ensureVisible(pseudoTile);
    await tester.pumpAndSettle();
    await tester.tap(pseudoTile);
    await tester.pumpAndSettle();
    final ctx2 = tester.element(find.byType(SettingsScreen));
    expect(AppLocalizations.of(ctx2).settingsTitle, startsWith('['));
  });

  testWidgets('BackendL10n and AppFormatters localize enums and numbers in ta and hi', (tester) async {
    SharedPreferences.setMockInitialValues({'preferred_language': 'ta'});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      _wrapApp(
        prefs: prefs,
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: Column(
                children: [
                  Text(BackendL10n.cropName(context, 'Tomato')),
                  Text(BackendL10n.irrigationStatus(context, 'irrigate_today')),
                  Text(BackendL10n.weatherCondition(context, 'Partly Cloudy')),
                  Text(AppFormatters.formatTempC(context, 31.5)),
                  Text(AppFormatters.formatCurrencyInr(context, 1500)),
                ],
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('தக்காளி'), findsOneWidget);
    expect(find.text('இன்று தண்ணீர் பாய்ச்சவும்'), findsOneWidget);
    expect(find.text('பகுதி மேகமூட்டம்'), findsOneWidget);
    expect(find.text('31.5°C'), findsOneWidget);
    expect(find.text('₹1,500'), findsOneWidget);
  });

  testWidgets('ApiClient sends Accept-Language and BackendL10n formats irrigation reason codes', (tester) async {
    String? sentLang;
    final mockHttp = MockClient((request) async {
      sentLang = request.headers['Accept-Language'];
      return http.Response(jsonEncode({}), 200);
    });
    final client = ApiClient(
      baseUrl: 'https://api.example.com',
      getAccessToken: () => 'jwt',
      getLanguageCode: () => 'hi',
      httpClient: mockHttp,
    );
    await client.getJson('/api/v1/weather');
    expect(sentLang, 'hi');

    SharedPreferences.setMockInitialValues({'preferred_language': 'hi'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _wrapApp(
        prefs: prefs,
        home: Builder(
          builder: (context) => Scaffold(
            body: Text(
              BackendL10n.irrigationReason(
                context,
                reasonCode: 'irr_today_deficit',
                reasonParams: {'et0_mm': 6.5, 'crop': 'Tomato', 'stage': 'flowering'},
                fallback: 'fallback',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('टमाटर'), findsOneWidget);
    expect(find.textContaining('6.5'), findsOneWidget);
  });

  group('Golden matrix: 8 screens x 3 locales x 2 themes', () {
    const sampleScan = ScanResult(
      id: 'scan-1',
      crop: 'Tomato',
      isPlantLeaf: true,
      imageQuality: 'good',
      visibleSymptoms: ['Concentric brown spots'],
      possibleIssues: ['Early blight'],
      generalCareTips: ['Remove affected lower leaves'],
      hasPendingReview: true,
    );

    final screens = <String, Widget Function()>{
      'home': () => Scaffold(body: HomeScreen(onSwitchTab: (_) {})),
      'climate_shield': () => const ClimateShieldScreen(),
      'neuro_irrigation': () => const NeuroIrrigationScreen(),
      'crop_doctor_result': () => const ScanResultScreen(scan: sampleScan),
      'crop_doctor': () => const Scaffold(body: CropDoctorScreen()),
      'farmbrain': () => const Scaffold(body: FarmBrainScreen()),
      'my_farm': () => const Scaffold(body: MyFarmOverviewScreen()),
      'add_plot': () => const AddPlotScreen(farmId: 'f-1'),
      'settings': () => const SettingsScreen(),
    };

    for (final entry in screens.entries) {
      for (final lang in ['en', 'ta', 'hi']) {
        for (final mode in ['light', 'dark']) {
          for (final scale in [1.0, 1.3]) {
            final tag = '${entry.key}_${lang}_${mode}_${scale.toStringAsFixed(1)}';
            testWidgets('golden $tag', (tester) async {
              tester.view.physicalSize = const Size(390, 844);
              tester.view.devicePixelRatio = 1.0;
              addTearDown(() => tester.view.resetPhysicalSize());

              SharedPreferences.setMockInitialValues({
                'preferred_language': lang,
                'has_selected_language': true,
                'theme_mode': mode,
              });
              final prefs = await SharedPreferences.getInstance();

              await tester.pumpWidget(
                _wrapApp(
                  prefs: prefs,
                  home: entry.value(),
                  textScale: scale,
                ),
              );
              await tester.pumpAndSettle();

              await expectLater(
                find.byType(MaterialApp),
                matchesGoldenFile('goldens/$tag.png'),
              );
            });
          }
        }
      }
    }
  });
}
