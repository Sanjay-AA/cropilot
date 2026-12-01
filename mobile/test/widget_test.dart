import 'dart:convert';

import 'package:cropilot/core/auth/auth_provider.dart';
import 'package:cropilot/core/network/api_client.dart';
import 'package:cropilot/core/theme/app_theme.dart';
import 'package:cropilot/features/home/auth_verify_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('ApiClient', () {
    test('attaches Bearer token and parses JSON response', () async {
      final mockHttp = MockClient((request) async {
        expect(request.url.toString(), 'https://api.example.com/me');
        expect(request.headers['Authorization'], 'Bearer test-jwt-123');
        return http.Response(
          jsonEncode({'user_id': 'u-1', 'email': 'a@b.com', 'role': 'authenticated'}),
          200,
        );
      });

      final client = ApiClient(
        baseUrl: 'https://api.example.com/',
        getAccessToken: () => 'test-jwt-123',
        httpClient: mockHttp,
      );

      final result = await client.getJson('/me');
      expect(result['user_id'], 'u-1');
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
        return http.Response('{}', 200);
      });

      final client = ApiClient(
        baseUrl: 'https://api.example.com',
        getAccessToken: () => null,
        httpClient: mockHttp,
        timeout: const Duration(milliseconds: 10),
      );

      expect(
        () => client.getJson('/me'),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'timeout')),
      );
    });
  });

  group('MeResult defensive parsing', () {
    test('handles null and non-string fields safely', () {
      final parsed = MeResult.fromJson({
        'user_id': null,
        'email': 12345,
        'role': null,
      });
      expect(parsed.userId, isNull);
      expect(parsed.email, isNull);
      expect(parsed.role, isNull);
      expect(parsed.isEmpty, isTrue);
    });
  });

  group('AuthVerifyHomeScreen', () {
    testWidgets('shows error with Retry button when /me fails', (tester) async {
      final mockHttp = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'error': {'code': 'unauthorized', 'message': 'Missing token'}
          }),
          401,
        );
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            apiClientProvider.overrideWithValue(
              ApiClient(
                baseUrl: 'https://api.example.com',
                getAccessToken: () => null,
                httpClient: mockHttp,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const AuthVerifyHomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.textContaining('Missing token'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('shows verified user details when /me succeeds', (tester) async {
      final mockHttp = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'user_id': 'farmer-999',
            'email': 'farmer@cropilot.in',
            'role': 'authenticated',
          }),
          200,
        );
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            apiClientProvider.overrideWithValue(
              ApiClient(
                baseUrl: 'https://api.example.com',
                getAccessToken: () => 'valid-token',
                httpClient: mockHttp,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const AuthVerifyHomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Supabase + Render Verified'), findsOneWidget);
      expect(find.text('farmer-999'), findsOneWidget);
      expect(find.text('farmer@cropilot.in'), findsOneWidget);
    });
  });
}
