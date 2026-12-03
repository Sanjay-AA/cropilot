import 'dart:convert';

import 'package:cropilot/core/auth/auth_provider.dart';
import 'package:cropilot/core/auth/demo_provider.dart';
import 'package:cropilot/core/network/api_client.dart';
import 'package:cropilot/core/theme/app_theme.dart';
import 'package:cropilot/core/widgets/demo_banner.dart';
import 'package:cropilot/features/auth/login_screen.dart';
import 'package:cropilot/features/crop_doctor/models/scan_models.dart';
import 'package:cropilot/features/crop_doctor/screens/crop_doctor_screen.dart';
import 'package:cropilot/features/crop_doctor/screens/scan_result_screen.dart';
import 'package:cropilot/features/farmbrain/providers/farmbrain_provider.dart';
import 'package:cropilot/features/farmbrain/screens/farmbrain_screen.dart';
import 'package:cropilot/features/farmbrain/services/voice_service.dart';
import 'package:cropilot/features/irrigation/models/irrigation_models.dart';
import 'package:cropilot/features/irrigation/screens/neuro_irrigation_screen.dart';
import 'package:cropilot/features/my_farm/models/farm_models.dart';
import 'package:cropilot/features/my_farm/screens/my_farm_overview_screen.dart';
import 'package:cropilot/features/weather/models/weather_models.dart';
import 'package:cropilot/features/weather/screens/home_screen.dart';
import 'package:cropilot/features/weather/widgets/weather_hero_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeGoTrueClient extends Fake implements GoTrueClient {
  _FakeGoTrueClient({this.user});
  final User? user;

  @override
  User? get currentUser => user;
}

class _FakeSupabaseClient extends Fake implements SupabaseClient {
  _FakeSupabaseClient({this.user});
  final User? user;

  @override
  GoTrueClient get auth => _FakeGoTrueClient(user: user);
}

void main() {
  group('ApiClient', () {
    test('attaches Bearer token and parses JSON list', () async {
      final mockHttp = MockClient((request) async {
        expect(request.url.toString(), 'https://api.example.com/farms');
        expect(request.headers['Authorization'], 'Bearer test-jwt-123');
        return http.Response(
          jsonEncode([
            {'id': 'f-1', 'name': 'Green Valley'}
          ]),
          200,
        );
      });

      final client = ApiClient(
        baseUrl: 'https://api.example.com/',
        getAccessToken: () => 'test-jwt-123',
        httpClient: mockHttp,
      );

      final result = await client.getJsonList('/farms');
      expect(result.length, 1);
      expect(result.first['name'], 'Green Valley');
    });

    test('parses structured backend error envelope', () async {
      final mockHttp = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'error': {'code': 'invalid_token', 'message': 'Expired token'}
          }),
          401,
        );
      });

      final client = ApiClient(
        baseUrl: 'https://api.example.com',
        getAccessToken: () => 'bad-jwt',
        httpClient: mockHttp,
      );

      expect(
        () => client.getJson('/me'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.code, 'code', 'invalid_token')
              .having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });

    test('throws timeout ApiException when request exceeds timeout', () async {
      final mockHttp = MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        return http.Response('[]', 200);
      });

      final client = ApiClient(
        baseUrl: 'https://api.example.com',
        getAccessToken: () => null,
        httpClient: mockHttp,
        timeout: const Duration(milliseconds: 10),
      );

      expect(
        () => client.getJsonList('/farms'),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'timeout')),
      );
    });
  });

  group('Defensive JSON parsing', () {
    test('Farm.fromJson handles null fields safely', () {
      final farm = Farm.fromJson({
        'id': 'farm-1',
        'name': null,
        'location': null,
        'total_area': 3,
      });
      expect(farm.id, 'farm-1');
      expect(farm.name, 'Unnamed Farm');
      expect(farm.location, isNull);
      expect(farm.totalArea, 3.0);
    });

    test('Plot.fromJson handles null fields safely', () {
      final plot = Plot.fromJson({
        'id': 'plot-1',
        'farm_id': 'farm-1',
        'name': 'North Field',
        'crop': 'Tomato',
        'area': '2.5',
        'growth_stage': null,
        'sowing_date': null,
      });
      expect(plot.area, 2.5);
      expect(plot.growthStage, 'Unknown');
      expect(plot.sowingDate, isNull);
    });
  });

  group('MyFarmOverviewScreen', () {
    testWidgets('shows empty state with Add your farm when user has no farms', (tester) async {
      final mockHttp = MockClient((request) async {
        return http.Response(jsonEncode([]), 200);
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(_FakeSupabaseClient()),
            apiClientProvider.overrideWithValue(
              ApiClient(
                baseUrl: 'https://api.example.com',
                getAccessToken: () => 'jwt',
                httpClient: mockHttp,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: MyFarmOverviewScreen()),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('No farm registered yet'), findsOneWidget);
      expect(find.text('Add your farm'), findsOneWidget);
    });

    testWidgets('shows error with Retry button when loading fails', (tester) async {
      final mockHttp = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'error': {'code': 'server_error', 'message': 'Backend unavailable'}
          }),
          500,
        );
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(_FakeSupabaseClient()),
            apiClientProvider.overrideWithValue(
              ApiClient(
                baseUrl: 'https://api.example.com',
                getAccessToken: () => 'jwt',
                httpClient: mockHttp,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: MyFarmOverviewScreen()),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Backend unavailable'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('shows farm and plots when data loads', (tester) async {
      final mockHttp = MockClient((request) async {
        if (request.url.path == '/farms') {
          return http.Response(
            jsonEncode([
              {
                'id': 'f-1',
                'name': 'Green Valley Farm',
                'location': 'Nashik, India',
                'total_area': 4.5,
                'area_unit': 'acres',
              }
            ]),
            200,
          );
        }
        return http.Response(
          jsonEncode([
            {
              'id': 'p-1',
              'farm_id': 'f-1',
              'name': 'Zone A',
              'crop': 'Tomato',
              'area': 2.0,
              'area_unit': 'acres',
              'growth_stage': 'Flowering',
            }
          ]),
          200,
        );
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(_FakeSupabaseClient()),
            apiClientProvider.overrideWithValue(
              ApiClient(
                baseUrl: 'https://api.example.com',
                getAccessToken: () => 'jwt',
                httpClient: mockHttp,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: MyFarmOverviewScreen()),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Green Valley Farm'), findsOneWidget);
      expect(find.text('Zone A · Tomato'), findsAtLeastNWidgets(1));
    });
  });

  group('FarmBrainScreen', () {
    testWidgets('shows welcome screen with suggestion chips when history is empty', (tester) async {
      final mockHttp = MockClient((request) async {
        return http.Response(jsonEncode([]), 200);
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(_FakeSupabaseClient()),
            apiClientProvider.overrideWithValue(
              ApiClient(
                baseUrl: 'https://api.example.com',
                getAccessToken: () => 'jwt',
                httpClient: mockHttp,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: FarmBrainScreen()),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Hello, Farmer!'), findsOneWidget);
      expect(find.text('Things you can ask'), findsOneWidget);
      expect(find.text('Irrigation'), findsOneWidget);
    });

    testWidgets('loads previous messages and renders markdown without raw asterisks', (tester) async {
      final mockHttp = MockClient((request) async {
        if (request.url.path == '/api/v1/farmbrain/messages') {
          return http.Response(
            jsonEncode([
              {
                'id': 'm1',
                'conversation_id': 'c1',
                'role': 'user',
                'content': 'How is my tomato crop?',
              },
              {
                'id': 'm2',
                'conversation_id': 'c1',
                'role': 'assistant',
                'content': '**Watering tip:** Keep soil moist.',
                'source_label': 'gemini',
              }
            ]),
            200,
          );
        }
        return http.Response(jsonEncode([]), 200);
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(_FakeSupabaseClient()),
            apiClientProvider.overrideWithValue(
              ApiClient(
                baseUrl: 'https://api.example.com',
                getAccessToken: () => 'jwt',
                httpClient: mockHttp,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: FarmBrainScreen()),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('How is my tomato crop?'), findsOneWidget);
      expect(find.textContaining('Watering tip:'), findsOneWidget);
      expect(find.textContaining('**'), findsNothing);
      expect(find.textContaining('Source: GEMINI'), findsOneWidget);
      expect(find.textContaining('AI-suggested, not a confirmed diagnosis'), findsOneWidget);
    });

    testWidgets('shows AI is busy, try again and Retry on rate limit', (tester) async {
      final mockHttp = MockClient((request) async {
        if (request.url.path == '/api/v1/farmbrain/chat') {
          return http.Response(
            jsonEncode({
              'error': {'code': 'gemini_rate_limit', 'message': 'AI is busy, try again'}
            }),
            429,
          );
        }
        return http.Response(jsonEncode([]), 200);
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(_FakeSupabaseClient()),
            apiClientProvider.overrideWithValue(
              ApiClient(
                baseUrl: 'https://api.example.com',
                getAccessToken: () => 'jwt',
                httpClient: mockHttp,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: FarmBrainScreen()),
          ),
        ),
      );

      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Irrigation'));
      await tester.pumpAndSettle();

      expect(find.text('AI is busy, try again'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });
  });

  group('CropDoctorScreen & ScanResultScreen', () {
    test('ScanResult.fromJson parses nullable fields defensively', () {
      final scan = ScanResult.fromJson({
        'id': 's-1',
        'crop': null,
        'is_plant_leaf': true,
        'visible_symptoms': ['Yellow spots', 123],
        'possible_issues': null,
      });
      expect(scan.crop, 'General');
      expect(scan.visibleSymptoms, ['Yellow spots']);
      expect(scan.possibleIssues, isEmpty);
      expect(scan.disclaimer, 'AI-suggested, not a confirmed diagnosis');
    });

    testWidgets('shows empty state when no inspections exist', (tester) async {
      final mockHttp = MockClient((_) async => http.Response(jsonEncode([]), 200));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(_FakeSupabaseClient()),
            apiClientProvider.overrideWithValue(
              ApiClient(
                baseUrl: 'https://api.example.com',
                getAccessToken: () => 'jwt',
                httpClient: mockHttp,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: CropDoctorScreen()),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Camera · Take a photo'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('No inspections yet'), 200);
      expect(find.text('No inspections yet'), findsOneWidget);
    });

    testWidgets('ScanResultScreen renders disclaimer and Scan another leaf', (tester) async {
      const scan = ScanResult(
        id: 's-1',
        crop: 'Tomato',
        isPlantLeaf: true,
        imageQuality: 'good',
        visibleSymptoms: ['Brown spots on lower leaves'],
        possibleIssues: ['Early foliar stress'],
        generalCareTips: ['Remove heavily affected leaves'],
        seeExpert: true,
        seeExpertReason: 'Visit your local Krishi Vigyan Kendra.',
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            home: const ScanResultScreen(scan: scan),
          ),
        ),
      );

      expect(find.text('AI-suggested, not a confirmed diagnosis'), findsOneWidget);
      expect(find.text('Brown spots on lower leaves'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Ask FarmBrain about this scan'), 200);
      expect(find.text('Ask FarmBrain about this scan'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Scan another leaf'), 200);
      expect(find.text('Scan another leaf'), findsOneWidget);
    });
  });

  group('HomeScreen & WeatherPayload', () {
    test('WeatherPayload.fromJson handles nullable fields defensively', () {
      final w = WeatherPayload.fromJson({
        'has_farm': true,
        'has_coordinates': false,
        'source': null,
        'stale': null,
        'current': null,
      });
      expect(w.hasFarm, isTrue);
      expect(w.hasCoordinates, isFalse);
      expect(w.source, 'unavailable');
      expect(w.stale, isFalse);
      expect(w.current, isNull);
    });

    testWidgets('HomeScreen shows Set farm location when coordinates are missing', (tester) async {
      final mockHttp = MockClient((request) async {
        if (request.url.path == '/api/v1/weather') {
          return http.Response(
            jsonEncode({
              'has_farm': true,
              'has_coordinates': false,
              'source': 'unavailable',
              'stale': false,
            }),
            200,
          );
        }
        if (request.url.path == '/api/v1/weather/alerts') {
          return http.Response(
            jsonEncode({
              'source': 'unavailable',
              'stale': false,
              'threshold_notice': 'prototype thresholds, not agronomically validated',
              'alerts': [],
            }),
            200,
          );
        }
        return http.Response(jsonEncode([]), 200);
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(_FakeSupabaseClient()),
            apiClientProvider.overrideWithValue(
              ApiClient(
                baseUrl: 'https://api.example.com',
                getAccessToken: () => 'jwt',
                httpClient: mockHttp,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(body: HomeScreen(onSwitchTab: (_) {})),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Set farm location'), findsAtLeastNWidgets(1));
    });

    testWidgets('HomeScreen shows real AQI/cloud cover when present and Coming next for NeuroIrrigation',
        (tester) async {
      final mockHttp = MockClient((request) async {
        if (request.url.path == '/api/v1/weather') {
          return http.Response(
            jsonEncode({
              'has_farm': true,
              'has_coordinates': true,
              'farm_id': 'f1',
              'farm_name': 'Green Valley',
              'location': 'Nashik, India',
              'source': 'live',
              'stale': false,
              'fetched_at': '2026-12-01T10:00:00Z',
              'current': {
                'temperature_c': 28.0,
                'humidity_pct': 60.0,
                'precipitation_mm': 0.0,
                'wind_speed_kmh': 10.0,
                'cloud_cover_pct': 15.0,
                'air_quality_index': 55.0,
                'condition': 'Clear Sky',
              },
            }),
            200,
          );
        }
        if (request.url.path == '/api/v1/weather/alerts') {
          return http.Response(
            jsonEncode({
              'source': 'live',
              'stale': false,
              'threshold_notice': 'prototype thresholds, not agronomically validated',
              'alerts': [],
            }),
            200,
          );
        }
        return http.Response(jsonEncode([]), 200);
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(_FakeSupabaseClient()),
            apiClientProvider.overrideWithValue(
              ApiClient(
                baseUrl: 'https://api.example.com',
                getAccessToken: () => 'jwt',
                httpClient: mockHttp,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(body: HomeScreen(onSwitchTab: (_) {})),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Air Quality\nIndex'), findsOneWidget);
      expect(find.text('55'), findsOneWidget);
      expect(find.text('Cloud Cover'), findsOneWidget);
      expect(find.text('15%'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Open NeuroIrrigation'), 200);
      expect(find.text('Open NeuroIrrigation'), findsOneWidget);
    });
  });

  group('NeuroIrrigationScreen & IrrigationOverview', () {
    test('IrrigationOverview.fromJson parses nullable fields defensively', () {
      final overview = IrrigationOverview.fromJson({
        'has_farm': true,
        'has_coordinates': false,
        'weather_source': null,
        'soil_moisture_pct': null,
        'log_summary': {'has_logs': false},
      });
      expect(overview.hasFarm, isTrue);
      expect(overview.soilMoisturePct, isNull);
      expect(overview.logSummary.hasLogs, isFalse);
    });

    testWidgets('shows No irrigation logged and model estimate label when logs are empty',
        (tester) async {
      final mockHttp = MockClient((request) async {
        if (request.url.path == '/api/v1/irrigation/overview') {
          return http.Response(
            jsonEncode({
              'has_farm': true,
              'has_coordinates': true,
              'farm': {'id': 'f1', 'name': 'Green Valley'},
              'plots': [],
              'weather_source': 'live',
              'stale': false,
              'soil_moisture_pct': 34.0,
              'soil_temperature_c': 29.0,
              'soil_source': 'model estimate',
              'moisture_trend': [],
              'recommendations': [],
              'log_summary': {'has_logs': false},
              'defaults_notice': 'prototype defaults, not agronomically validated',
            }),
            200,
          );
        }
        return http.Response(jsonEncode([]), 200);
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(_FakeSupabaseClient()),
            apiClientProvider.overrideWithValue(
              ApiClient(
                baseUrl: 'https://api.example.com',
                getAccessToken: () => 'jwt',
                httpClient: mockHttp,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const NeuroIrrigationScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('No irrigation logged'), findsAtLeastNWidgets(1));
      expect(find.textContaining('Model estimate (Open-Meteo), not a sensor reading'),
          findsAtLeastNWidgets(1));
    });
  });

  testWidgets('HomeScreen capitalises user name and shows local-time greeting', (tester) async {
    const fakeUser = User(
      id: 'u-1',
      appMetadata: {},
      userMetadata: {'full_name': 'sanjay anand'},
      aud: 'authenticated',
      createdAt: '2026-12-01T00:00:00Z',
    );
    final mockHttp = MockClient((request) async {
      if (request.url.path == '/api/v1/weather') {
        return http.Response(
          jsonEncode({'has_farm': false, 'has_coordinates': false, 'source': 'unavailable'}),
          200,
        );
      }
      if (request.url.path == '/api/v1/weather/alerts') {
        return http.Response(
          jsonEncode({
            'source': 'unavailable',
            'stale': false,
            'threshold_notice': 'prototype thresholds, not agronomically validated',
            'alerts': [],
          }),
          200,
        );
      }
      return http.Response(jsonEncode([]), 200);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          supabaseClientProvider.overrideWithValue(_FakeSupabaseClient(user: fakeUser)),
          apiClientProvider.overrideWithValue(
            ApiClient(
              baseUrl: 'https://api.example.com',
              getAccessToken: () => 'jwt',
              httpClient: mockHttp,
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: HomeScreen(onSwitchTab: (_) {})),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Sanjay Anand'), findsOneWidget);
    final hour = DateTime.now().hour;
    final expectedGreeting = hour < 12
        ? 'Good Morning'
        : (hour < 17 ? 'Good Afternoon' : 'Good Evening');
    expect(find.text(expectedGreeting), findsOneWidget);
  });

  group('Redesigned weather hero cards', () {
    testWidgets('HomeWeatherHeroCard hides AQI tile when null and shows when present',
        (tester) async {
      const weatherNoAqi = WeatherPayload(
        hasFarm: true,
        hasCoordinates: true,
        source: 'live',
        stale: false,
        location: 'Erode, Tamil Nadu, India',
        fetchedAt: '2026-12-01T10:00:00Z',
        current: WeatherCurrent(
          temperatureC: 28.0,
          cloudCoverPct: 10.0,
          airQualityIndex: null,
          isDay: true,
          condition: 'Clear Sky',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: HomeWeatherHeroCard(weather: weatherNoAqi)),
        ),
      );
      expect(find.text('Cloud Cover'), findsOneWidget);
      expect(find.text('Air Quality\nIndex'), findsNothing);

      const weatherWithAqi = WeatherPayload(
        hasFarm: true,
        hasCoordinates: true,
        source: 'live',
        stale: false,
        location: 'Erode, Tamil Nadu, India',
        fetchedAt: '2026-12-01T10:00:00Z',
        current: WeatherCurrent(
          temperatureC: 28.0,
          cloudCoverPct: 10.0,
          airQualityIndex: 72.0,
          isDay: true,
          condition: 'Clear Sky',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: HomeWeatherHeroCard(weather: weatherWithAqi)),
        ),
      );
      expect(find.text('Air Quality\nIndex'), findsOneWidget);
      expect(find.text('Moderate'), findsOneWidget);
      expect(find.text('Cloud Cover'), findsOneWidget);
      expect(find.text('Clear'), findsOneWidget);
    });

    testWidgets('ClimateShieldHeroCard shows night moon icon, sanitized condition, and glass metrics',
        (tester) async {
      const nightWeather = WeatherPayload(
        hasFarm: true,
        hasCoordinates: true,
        source: 'cached',
        stale: false,
        location: 'Tiruchengode, Erode, Tamil Nadu, India',
        fetchedAt: '2026-12-01T15:30:00Z',
        current: WeatherCurrent(
          temperatureC: 23.4,
          humidityPct: 74.0,
          precipitationMm: 0.2,
          windSpeedKmh: 9.0,
          isDay: false,
          condition: 'Partlycloudy_night',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: ClimateShieldHeroCard(weather: nightWeather)),
        ),
      );

      expect(find.byIcon(Icons.nightlight_round), findsOneWidget);
      expect(find.text('Partly cloudy night'), findsOneWidget);
      expect(find.text('Humidity'), findsOneWidget);
      expect(find.text('74%'), findsOneWidget);
      expect(find.text('Rainfall'), findsOneWidget);
      expect(find.text('0.2 mm'), findsOneWidget);
      expect(find.text('Wind Speed'), findsOneWidget);
      expect(find.text('9 km/h'), findsOneWidget);
    });
  });

  testWidgets('FarmBrainScreen shows dismissible scan chip, pre-filled draft, and adaptive chips',
      (tester) async {
    final mockHttp = MockClient((request) async {
      return http.Response(jsonEncode([]), 200);
    });

    final container = ProviderContainer(
      overrides: [
        supabaseClientProvider.overrideWithValue(_FakeSupabaseClient()),
        apiClientProvider.overrideWithValue(
          ApiClient(
            baseUrl: 'https://api.example.com',
            getAccessToken: () => 'jwt',
            httpClient: mockHttp,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: FarmBrainScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    container.read(farmBrainProvider.notifier).attachScanContext(
          scanId: 'scan-42',
          scanDate: '2026-12-01',
          prefillMessage: 'What does this result mean for my Tomato?',
        );
    await tester.pumpAndSettle();

    expect(find.text('Discussing scan from 2026-12-01'), findsOneWidget);
    expect(find.text('What does this result mean for my Tomato?'), findsOneWidget);
    expect(find.text('Explain my latest scan'), findsOneWidget);
    expect(find.text('Is it safe to spray today?'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Discussing scan from 2026-12-01'), findsNothing);
  });

  group('Demo mode UI', () {
    testWidgets('LoginScreen shows Try demo button', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(_FakeSupabaseClient()),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const LoginScreen(),
          ),
        ),
      );
      expect(find.text('Try demo'), findsOneWidget);
    });

    testWidgets('DemoModeBanner shows banner, scenarios, reset and exit', (tester) async {
      final mockHttp = MockClient((request) async {
        if (request.url.path == '/api/v1/demo/start') {
          return http.Response(
            jsonEncode({'access_token': 'demo-jwt', 'scenario': 'normal'}),
            200,
          );
        }
        return http.Response(jsonEncode({'scenario': 'dry_spell'}), 200);
      });

      final container = ProviderContainer(
        overrides: [
          supabaseClientProvider.overrideWithValue(_FakeSupabaseClient()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              baseUrl: 'https://api.example.com',
              getAccessToken: () => null,
              httpClient: mockHttp,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(
              body: Column(
                children: [DemoModeBanner(), Expanded(child: SizedBox())],
              ),
            ),
          ),
        ),
      );

      expect(find.text('DEMO MODE. Simulated data, not real sensors'), findsNothing);

      final ok = await container.read(demoProvider.notifier).enterDemo();
      expect(ok, isTrue);
      await tester.pumpAndSettle();

      expect(find.text('DEMO MODE. Simulated data, not real sensors'), findsOneWidget);
      expect(find.text('Dry spell'), findsOneWidget);
      expect(find.text('Rainy week'), findsOneWidget);
      expect(find.text('Normal'), findsOneWidget);
      expect(find.text('Reset demo'), findsOneWidget);
      expect(find.text('Exit demo'), findsOneWidget);

      await tester.tap(find.text('Exit demo'));
      await tester.pumpAndSettle();
      expect(find.text('DEMO MODE. Simulated data, not real sensors'), findsNothing);
    });
  });

  group('Voice additions', () {
    test('prepareSpeechText strips markdown and repeated disclaimer', () {
      const raw = '**Water today**. AI-suggested, not a confirmed diagnosis. Check *soil*.';
      expect(prepareSpeechText(raw), 'Water today . Check soil .');
    });

    testWidgets('FarmBrainScreen shows EN/TA/HI chips and sends response_style=spoken on voice',
        (tester) async {
      String? capturedResponseStyle;
      final mockHttp = MockClient((request) async {
        if (request.url.path == '/api/v1/farmbrain/chat') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          capturedResponseStyle = body['response_style'] as String?;
          return http.Response(
            jsonEncode({
              'reply': 'Water your Tomato plot lightly this evening.',
              'conversation_id': 'c-voice',
              'source': 'gemini',
            }),
            200,
          );
        }
        return http.Response(jsonEncode([]), 200);
      });

      final fakeVoice = _FakeVoiceService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(_FakeSupabaseClient()),
            voiceServiceProvider.overrideWithValue(fakeVoice),
            apiClientProvider.overrideWithValue(
              ApiClient(
                baseUrl: 'https://api.example.com',
                getAccessToken: () => 'jwt',
                httpClient: mockHttp,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: FarmBrainScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('EN'), findsOneWidget);
      expect(find.text('TA'), findsOneWidget);
      expect(find.text('HI'), findsOneWidget);
      expect(find.byIcon(Icons.mic_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.mic_rounded));
      await tester.pumpAndSettle();

      expect(capturedResponseStyle, 'spoken');
      expect(fakeVoice.spokenTexts, ['Water your Tomato plot lightly this evening.']);
    });
  });

  testWidgets('ScanResultScreen renders Treatment Options tabs, pending review banner, and safety box',
      (tester) async {
    const scanWithTreatments = ScanResult(
      id: 's-tr-1',
      crop: 'Tomato',
      isPlantLeaf: true,
      imageQuality: 'good',
      issueKeys: ['tomato_early_blight'],
      possibleIssues: ['Early blight (Alternaria solani): Concentric rings'],
      hasPendingReview: true,
      treatmentOptions: TreatmentOptionsGrouped(
        chemical: [
          TreatmentGuideline(
            id: 'tg-1',
            crop: 'Tomato',
            issueKey: 'tomato_early_blight',
            issueName: 'Early blight',
            category: 'chemical',
            productOrMethod: 'Mancozeb 75% WP foliar spray',
            usageAmountText: '2 g per litre of water',
            applicationFrequency: 'Repeat twice at 7 to 15-day interval',
            safetyNotes: 'Wear mask and gloves.',
            sourceName: 'TNAU Agritech Portal',
            sourceUrl: 'https://agritech.tnau.ac.in',
            sourceYear: 2024,
            reviewStatus: 'pending_expert_review',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: const ScanResultScreen(scan: scanWithTreatments),
        ),
      ),
    );

    await tester.scrollUntilVisible(find.text('Treatment Options'), 200);
    expect(find.text('Treatment Options'), findsOneWidget);
    expect(find.text('Reference guidance, review status: pending expert review'), findsOneWidget);
    expect(find.text('Safety Reminders'), findsOneWidget);

    await tester.tap(find.text('Chemical (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Mancozeb 75% WP foliar spray'), findsOneWidget);
    expect(find.text('Usage: 2 g per litre of water'), findsOneWidget);
    expect(find.text('Source: TNAU Agritech Portal (2024)'), findsOneWidget);
  });
}

class _FakeVoiceService extends VoiceService {
  final List<String> spokenTexts = [];

  @override
  Future<Map<VoiceLanguage, VoiceLanguageStatus>> checkLanguageAvailability() async {
    return {
      for (final lang in VoiceLanguage.values)
        lang: const VoiceLanguageStatus(sttAvailable: true, ttsAvailable: true),
    };
  }

  @override
  Future<bool> startListening({
    required VoiceLanguage language,
    required ValueChanged<String> onPartialOrFinal,
    required VoidCallback onDone,
  }) async {
    onPartialOrFinal('Should I irrigate today?');
    onDone();
    return true;
  }

  @override
  Future<void> stopListening() async {}

  @override
  Future<void> speak(String rawText, {required VoiceLanguage language}) async {
    spokenTexts.add(prepareSpeechText(rawText));
  }

  @override
  Future<void> stopSpeaking() async {}
}
