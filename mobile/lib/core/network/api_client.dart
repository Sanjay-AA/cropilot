import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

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

/// Defensive helper: converts int/double/num to double? safely.
double? asNullableDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

/// HTTP client for the CROPILOT FastAPI backend.
/// Enforces a 15-second timeout and attaches Supabase Bearer tokens.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required String? Function() getAccessToken,
    String Function()? getLanguageCode,
    http.Client? httpClient,
    Duration timeout = const Duration(seconds: 15),
  })  : _baseUrl = baseUrl.endsWith('/')
            ? baseUrl.substring(0, baseUrl.length - 1)
            : baseUrl,
        _getAccessToken = getAccessToken,
        _getLanguageCode = getLanguageCode,
        _httpClient = httpClient ?? http.Client(),
        _timeout = timeout;

  final String _baseUrl;
  final String? Function() _getAccessToken;
  final String Function()? _getLanguageCode;
  final http.Client _httpClient;
  final Duration _timeout;

  Map<String, String> _buildHeaders({bool hasBody = false}) {
    final token = _getAccessToken();
    final lang = _getLanguageCode?.call().trim();
    return <String, String>{
      'Accept': 'application/json',
      if (hasBody) 'Content-Type': 'application/json',
      if (lang != null && lang.isNotEmpty) 'Accept-Language': lang,
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Uri _buildUri(String path) {
    if (_baseUrl.isEmpty) {
      throw const ApiException(
        code: 'missing_api_url',
        message: 'API_BASE_URL is not configured. Pass --dart-define=API_BASE_URL=...',
      );
    }
    return Uri.parse('$_baseUrl$path');
  }

  Future<Map<String, dynamic>> getJson(String path) async {
    final raw = await _send(() => _httpClient.get(_buildUri(path), headers: _buildHeaders()));
    if (raw is Map<String, dynamic>) return raw;
    throw const ApiException(
      code: 'invalid_response',
      message: 'Expected a JSON object from the server.',
    );
  }

  Future<List<Map<String, dynamic>>> getJsonList(String path) async {
    final raw = await _send(() => _httpClient.get(_buildUri(path), headers: _buildHeaders()));
    if (raw is List) {
      return raw.whereType<Map<String, dynamic>>().toList();
    }
    throw const ApiException(
      code: 'invalid_response',
      message: 'Expected a JSON list from the server.',
    );
  }

  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body, {
    Duration? timeoutOverride,
  }) async {
    final raw = await _send(
      () => _httpClient.post(
        _buildUri(path),
        headers: _buildHeaders(hasBody: true),
        body: jsonEncode(body),
      ),
      timeoutOverride: timeoutOverride,
    );
    if (raw is Map<String, dynamic>) return raw;
    throw const ApiException(
      code: 'invalid_response',
      message: 'Expected a JSON object from the server.',
    );
  }

  /// Stream Server-Sent Events (SSE) JSON payloads from a POST endpoint.
  Stream<Map<String, dynamic>> postSse(
    String path,
    Map<String, dynamic> body, {
    Duration? timeoutOverride,
  }) async* {
    final request = http.Request('POST', _buildUri(path));
    final headers = _buildHeaders(hasBody: true);
    headers['Accept'] = 'text/event-stream';
    request.headers.addAll(headers);
    request.body = jsonEncode(body);

    final effectiveTimeout = timeoutOverride ?? _timeout;
    final http.StreamedResponse response;
    try {
      response = await _httpClient.send(request).timeout(effectiveTimeout);
    } on TimeoutException {
      throw const ApiException(
        code: 'timeout',
        message: 'Request timed out. Please try again.',
      );
    } on SocketException catch (e) {
      throw ApiException(
        code: 'network_error',
        message: 'Could not reach server ($_baseUrl): ${e.message}',
      );
    }

    if (response.statusCode >= 400) {
      final rawBody = await response.stream.bytesToString();
      String code = 'http_${response.statusCode}';
      String message = 'Request failed with status ${response.statusCode}.';
      try {
        final decoded = jsonDecode(rawBody);
        if (decoded is Map<String, dynamic>) {
          final detail = decoded['detail'];
          if (detail is Map<String, dynamic>) {
            code = asNullableString(detail['code']) ?? code;
            message = asNullableString(detail['message']) ?? message;
          } else if (detail is String && detail.isNotEmpty) {
            message = detail;
          }
        }
      } catch (_) {}
      throw ApiException(code: code, message: message, statusCode: response.statusCode);
    }

    final lines = response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter());
    await for (final line in lines) {
      if (!line.startsWith('data:')) continue;
      final jsonStr = line.substring(5).trim();
      if (jsonStr.isEmpty) continue;
      try {
        final decoded = jsonDecode(jsonStr);
        if (decoded is Map<String, dynamic>) {
          yield decoded;
        }
      } catch (_) {
        // Ignore malformed SSE chunks
      }
    }
  }

  Future<Map<String, dynamic>> patchJson(path, Map<String, dynamic> body) async {
    final raw = await _send(
      () => _httpClient.patch(
        _buildUri(path),
        headers: _buildHeaders(hasBody: true),
        body: jsonEncode(body),
      ),
    );
    if (raw is Map<String, dynamic>) return raw;
    throw const ApiException(
      code: 'invalid_response',
      message: 'Expected a JSON object from the server.',
    );
  }

  Future<Map<String, dynamic>> putJson(String path, Map<String, dynamic> body) async {
    final raw = await _send(
      () => _httpClient.put(
        _buildUri(path),
        headers: _buildHeaders(hasBody: true),
        body: jsonEncode(body),
      ),
    );
    if (raw is Map<String, dynamic>) return raw;
    throw const ApiException(
      code: 'invalid_response',
      message: 'Expected a JSON object from the server.',
    );
  }

  Future<void> delete(String path) async {
    await _send(
      () => _httpClient.delete(_buildUri(path), headers: _buildHeaders()),
      allowEmpty: true,
    );
  }

  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required Map<String, String> fields,
    required String fileField,
    required List<int> fileBytes,
    required String fileName,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final uri = _buildUri(path);
    final token = _getAccessToken();

    try {
      final request = http.MultipartRequest('POST', uri);
      request.headers['Accept'] = 'application/json';
      final lang = _getLanguageCode?.call().trim();
      if (lang != null && lang.isNotEmpty) {
        request.headers['Accept-Language'] = lang;
      }
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      request.fields.addAll(fields);
      request.files.add(
        http.MultipartFile.fromBytes(
          fileField,
          fileBytes,
          filename: fileName,
          contentType: _inferImageMediaType(fileName),
        ),
      );

      final streamed = await _httpClient.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamed).timeout(timeout);
      final raw = _decodeResponse(response);
      if (raw is Map<String, dynamic>) return raw;
      throw const ApiException(
        code: 'invalid_response',
        message: 'Expected a JSON object from the server.',
      );
    } on TimeoutException {
      throw const ApiException(
        code: 'timeout',
        message: 'Scan timed out after 30 seconds. Please try again.',
      );
    } on SocketException catch (e) {
      throw ApiException(
        code: 'network_error',
        message: 'Could not reach server ($_baseUrl): ${e.message}',
      );
    } on http.ClientException catch (e) {
      throw ApiException(
        code: 'network_error',
        message: 'Network request failed: ${e.message}',
      );
    }
  }

  MediaType _inferImageMediaType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return MediaType('image', 'png');
    if (lower.endsWith('.webp')) return MediaType('image', 'webp');
    return MediaType('image', 'jpeg');
  }

  Future<dynamic> _send(
    Future<http.Response> Function() requestFn, {
    bool allowEmpty = false,
    Duration? timeoutOverride,
  }) async {
    try {
      final response = await requestFn().timeout(timeoutOverride ?? _timeout);
      return _decodeResponse(response, allowEmpty: allowEmpty);
    } on TimeoutException {
      throw const ApiException(
        code: 'timeout',
        message: 'Request timed out after 15 seconds. Please check your connection and retry.',
      );
    } on SocketException catch (e) {
      throw ApiException(
        code: 'network_error',
        message: 'Could not reach server ($_baseUrl): ${e.message}',
      );
    } on http.ClientException catch (e) {
      throw ApiException(
        code: 'network_error',
        message: 'Network request failed: ${e.message}',
      );
    }
  }

  dynamic _decodeResponse(http.Response response, {bool allowEmpty = false}) {
    dynamic decoded;
    if (response.body.isNotEmpty) {
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        // Non-JSON body handled below.
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (allowEmpty && response.body.isEmpty) return null;
      if (decoded != null) return decoded;
      throw ApiException(
        code: 'invalid_response',
        message: 'Server returned an unexpected response format.',
        statusCode: response.statusCode,
      );
    }

    if (decoded is Map<String, dynamic>) {
      final errorObj = decoded['error'];
      if (errorObj is Map<String, dynamic>) {
        throw ApiException(
          code: asNullableString(errorObj['code']) ?? 'http_${response.statusCode}',
          message: asNullableString(errorObj['message']) ?? 'Request failed (${response.statusCode})',
          statusCode: response.statusCode,
        );
      }
    }

    throw ApiException(
      code: 'http_${response.statusCode}',
      message: 'Server returned status ${response.statusCode}',
      statusCode: response.statusCode,
    );
  }
}
