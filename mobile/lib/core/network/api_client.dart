import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Structured API exception surfaced to UI screens.
class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
  });

  final String code;
  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException($code, status=$statusCode): $message';
}

/// Defensive helper: never casts nullable dynamic values with `as String`.
String? asNullableString(Object? value) {
  if (value is String) return value;
  return null;
}

/// HTTP client for the CROPILOT FastAPI backend.
/// Enforces a 15-second timeout and attaches Supabase Bearer tokens.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required String? Function() getAccessToken,
    http.Client? httpClient,
    Duration timeout = const Duration(seconds: 15),
  })  : _baseUrl = baseUrl.endsWith('/')
            ? baseUrl.substring(0, baseUrl.length - 1)
            : baseUrl,
        _getAccessToken = getAccessToken,
        _httpClient = httpClient ?? http.Client(),
        _timeout = timeout;

  final String _baseUrl;
  final String? Function() _getAccessToken;
  final http.Client _httpClient;
  final Duration _timeout;

  Future<Map<String, dynamic>> getJson(String path) async {
    if (_baseUrl.isEmpty) {
      throw const ApiException(
        code: 'missing_api_url',
        message: 'API_BASE_URL is not configured. Pass --dart-define=API_BASE_URL=...',
      );
    }

    final uri = Uri.parse('$_baseUrl$path');
    final token = _getAccessToken();

    final headers = <String, String>{
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    try {
      final response = await _httpClient.get(uri, headers: headers).timeout(_timeout);
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException(
        code: 'timeout',
        message: 'Request timed out after 15 seconds. Please check your connection and retry.',
      );
    } on SocketException {
      throw const ApiException(
        code: 'network_error',
        message: 'Could not reach the server. Please check your internet connection.',
      );
    } on http.ClientException catch (e) {
      throw ApiException(
        code: 'network_error',
        message: 'Network request failed: ${e.message}',
      );
    }
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    Map<String, dynamic>? decoded;
    try {
      final raw = jsonDecode(response.body);
      if (raw is Map<String, dynamic>) {
        decoded = raw;
      }
    } catch (_) {
      // Non-JSON body handled below.
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded != null) return decoded;
      throw ApiException(
        code: 'invalid_response',
        message: 'Server returned an unexpected response format.',
        statusCode: response.statusCode,
      );
    }

    // Parse our backend's structured error envelope: {"error": {"code", "message"}}
    final errorObj = decoded?['error'];
    if (errorObj is Map<String, dynamic>) {
      throw ApiException(
        code: asNullableString(errorObj['code']) ?? 'http_${response.statusCode}',
        message: asNullableString(errorObj['message']) ?? 'Request failed (${response.statusCode})',
        statusCode: response.statusCode,
      );
    }

    throw ApiException(
      code: 'http_${response.statusCode}',
      message: 'Server returned status ${response.statusCode}',
      statusCode: response.statusCode,
    );
  }
}
