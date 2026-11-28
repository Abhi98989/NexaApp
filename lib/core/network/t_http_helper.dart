import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../constants/api_endpoints.dart';
import '../services/session_cleanup_service.dart';
import '../storage/local_storage_service.dart';
import '../storage/secure_storage_service.dart';
import 'api_response.dart';
import 'network_exceptions.dart';

class THttpHelper {
  final LocalStorage storage = LocalStorage();
  final SecureStorageService _secureStorage = SecureStorageService();

  /// Returns true only when [url] targets the configured API host.
  static bool isTrustedApiHost(String url, {String? customBaseUrl}) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.host.isEmpty) return false;
    final apiHost = Uri.parse(ApiEndpoints.baseUrl).host;
    if (uri.host == apiHost || uri.host == 'edu.thenexaedu.com') return true;
    if (!kReleaseMode && customBaseUrl != null && customBaseUrl.isNotEmpty) {
      final customHost = Uri.tryParse(customBaseUrl)?.host;
      if (customHost != null &&
          customHost.isNotEmpty &&
          uri.host == customHost) {
        return true;
      }
    }
    return false;
  }

  String? getCustomBaseUrl() {
    if (kReleaseMode) return null;
    final custom = storage.getDataSync('baseUrl')?.toString().trim();
    return (custom != null && custom.isNotEmpty) ? custom : null;
  }

  String? firstNonEmpty(List<dynamic> values) {
    for (final v in values) {
      if (v != null && v.toString().isNotEmpty) {
        return v.toString();
      }
    }
    return null;
  }

  Future<String?> readSecure(String key) async {
    return _secureStorage.read(key) ?? await _secureStorage.readAsync(key);
  }

  Future<Map<String, String>> getHeaders({String? url}) async {
    final includeAuth =
        url == null || isTrustedApiHost(url, customBaseUrl: getCustomBaseUrl());
    final savedCookies = includeAuth ? await readSecure('saved_cookies') : null;
    final token = includeAuth
        ? firstNonEmpty([
            await readSecure('token'),
            await readSecure('nexa_access_token'),
            await readSecure('nexa_session'),
          ])
        : null;

    String cookieHeader = '';
    if (savedCookies != null && savedCookies.isNotEmpty) {
      cookieHeader = savedCookies;
    } else if (token != null) {
      cookieHeader = 'nexa_session=$token; nexa_access_token=$token';
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'User-Agent': 'SikshyaNexaApp/1.0 (Mobile; Android/iOS)',
      if (includeAuth && token != null) 'Authorization': 'Bearer $token',
      if (includeAuth && cookieHeader.isNotEmpty) 'Cookie': cookieHeader,
    };
  }

  Future<void> processSetCookie(String? setCookie) async {
    if (setCookie == null || setCookie.isEmpty) return;

    final existingCookies = await readSecure('saved_cookies') ?? '';
    final Map<String, String> cookieJar = {};
    if (existingCookies.isNotEmpty) {
      for (final part in existingCookies.split(';')) {
        final pair = part.trim().split('=');
        if (pair.length >= 2) {
          cookieJar[pair[0].trim()] = pair.sublist(1).join('=').trim();
        }
      }
    }

    const allowedCookies = {
      'nexa_session',
      'nexa_access_token',
      'nexa_refresh_token',
    };
    final matches = RegExp(
      r'([a-zA-Z0-9_\-]+)=([^;,\s]+)',
    ).allMatches(setCookie);
    for (final match in matches) {
      final key = match.group(1);
      final value = match.group(2);
      if (key != null && value != null && allowedCookies.contains(key)) {
        cookieJar[key] = value;
        await _secureStorage.write(key, value);
      }
    }

    final newCookieString = cookieJar.entries
        .map((e) => '${e.key}=${e.value}')
        .join('; ');
    await _secureStorage.write('saved_cookies', newCookieString);
    if (cookieJar.containsKey('nexa_access_token')) {
      await _secureStorage.write('token', cookieJar['nexa_access_token']!);
    } else if (cookieJar.containsKey('nexa_session')) {
      await _secureStorage.write('token', cookieJar['nexa_session']!);
    }
  }

  Future<String> buildUrl(String endpoint) async {
    if (endpoint.startsWith('http')) return endpoint;
    String baseUrl = ApiEndpoints.baseUrl;
    if (!kReleaseMode) {
      final customBaseUrl = storage.getDataSync('baseUrl');
      if (customBaseUrl != null && customBaseUrl.toString().trim().isNotEmpty) {
        baseUrl = customBaseUrl.toString().trim();
      }
    }

    if (baseUrl.endsWith('/')) {
      baseUrl = baseUrl.substring(0, baseUrl.length - 1);
    }
    String normalizedEndpoint = endpoint;
    if (!normalizedEndpoint.startsWith('/')) {
      normalizedEndpoint = '/$normalizedEndpoint';
    }

    if (baseUrl.endsWith('/api/v1') &&
        normalizedEndpoint.startsWith('/api/v1/')) {
      normalizedEndpoint = normalizedEndpoint.substring(7);
    }

    return '$baseUrl$normalizedEndpoint';
  }

  Future<ApiResponse<dynamic>> request(
    String endpoint, {
    String method = 'GET',
    dynamic data,
  }) async {
    try {
      final url = await buildUrl(endpoint);
      final headers = await getHeaders(url: url);
      if (kDebugMode) {
        log('THttpHelper Request: [$method] $url');
      }

      http.Response response;
      switch (method.toUpperCase()) {
        case 'POST':
          response = await http
              .post(
                Uri.parse(url),
                headers: headers,
                body: data != null ? json.encode(data) : null,
              )
              .timeout(const Duration(seconds: 15));
          break;
        case 'PUT':
          response = await http
              .put(
                Uri.parse(url),
                headers: headers,
                body: data != null ? json.encode(data) : null,
              )
              .timeout(const Duration(seconds: 15));
          break;
        case 'PATCH':
          response = await http
              .patch(
                Uri.parse(url),
                headers: headers,
                body: data != null ? json.encode(data) : null,
              )
              .timeout(const Duration(seconds: 15));
          break;
        case 'DELETE':
          response = await http
              .delete(Uri.parse(url), headers: headers)
              .timeout(const Duration(seconds: 15));
          break;
        default:
          response = await http
              .get(Uri.parse(url), headers: headers)
              .timeout(const Duration(seconds: 15));
      }

      if (isTrustedApiHost(url, customBaseUrl: getCustomBaseUrl())) {
        await processSetCookie(response.headers['set-cookie']);
      }

      final result = handleResponse(response, endpoint: endpoint);
      return ApiResponse.success(result);
    } on SocketException {
      return const ApiResponse.failure(
        'No internet connection. Please check your network.',
      );
    } on TimeoutException {
      return const ApiResponse.failure('Connection timeout. Please try again.');
    } on NetworkException catch (e) {
      return ApiResponse.failure(e.message);
    } catch (e) {
      return ApiResponse.failure(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<ApiResponse<dynamic>> get(String endpoint) =>
      request(endpoint, method: 'GET');
  Future<ApiResponse<dynamic>> post(String endpoint, {dynamic data}) =>
      request(endpoint, method: 'POST', data: data);
  Future<ApiResponse<dynamic>> put(String endpoint, {dynamic data}) =>
      request(endpoint, method: 'PUT', data: data);
  Future<ApiResponse<dynamic>> patch(String endpoint, {dynamic data}) =>
      request(endpoint, method: 'PATCH', data: data);
  Future<ApiResponse<dynamic>> delete(String endpoint) =>
      request(endpoint, method: 'DELETE');

  Future<ApiResponse<dynamic>> uploadFile(
    String endpoint,
    String filePath, {
    String fieldName = 'file',
  }) async {
    try {
      final url = await buildUrl(endpoint);
      final rawHeaders = await getHeaders(url: url);
      // Remove content-type as multipart sets its own with boundaries
      rawHeaders.remove('Content-Type');

      if (kDebugMode) {
        log('THttpHelper Upload: $url');
      }

      final request = http.MultipartRequest('POST', Uri.parse(url));
      request.headers.addAll(rawHeaders);
      request.files.add(await http.MultipartFile.fromPath(fieldName, filePath));

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );
      final response = await http.Response.fromStream(
        streamedResponse,
      ).timeout(const Duration(seconds: 60));

      if (isTrustedApiHost(url, customBaseUrl: getCustomBaseUrl())) {
        await processSetCookie(response.headers['set-cookie']);
      }

      final result = handleResponse(response, endpoint: endpoint);
      return ApiResponse.success(result);
    } on SocketException {
      return const ApiResponse.failure(
        'No internet connection. Please check your network.',
      );
    } on TimeoutException {
      return const ApiResponse.failure('Connection timeout. Please try again.');
    } on NetworkException catch (e) {
      return ApiResponse.failure(e.message);
    } catch (e) {
      return ApiResponse.failure(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<ApiResponse<File>> downloadFile(
    String endpoint,
    String savePath,
  ) async {
    try {
      final url = await buildUrl(endpoint);
      final rawHeaders = await getHeaders(url: url);
      rawHeaders.remove('Content-Type');
      rawHeaders.remove('Accept');
      rawHeaders['Accept'] = '*/*';
      if (kDebugMode) {
        log('THttpHelper Download: $url');
      }
      final response = await http
          .get(Uri.parse(url), headers: rawHeaders)
          .timeout(const Duration(seconds: 30));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final file = File(savePath);
        await file.writeAsBytes(response.bodyBytes);
        return ApiResponse.success(file);
      } else {
        if (response.statusCode == 401) {
          unawaited(SessionCleanupService.handleUnauthorizedOnce());
        }
        return ApiResponse.failure(
          'Failed to download file (HTTP ${response.statusCode})',
        );
      }
    } catch (e) {
      return ApiResponse.failure(e.toString());
    }
  }

  dynamic handleResponse(http.Response response, {String? endpoint}) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      final decoded = json.decode(response.body);
      if (kDebugMode) {
        log('Response 200 Body: $decoded');
      }

      if (decoded is Map<String, dynamic>) {
        if (decoded['success'] == false) {
          throw NetworkException(decoded['message'] ?? 'Operation failed');
        }
        final internalStatus = decoded['status'] ?? decoded['statusCode'];
        if (internalStatus != null) {
          final statusInt = int.tryParse(internalStatus.toString());
          if (statusInt != null && statusInt != 200 && statusInt != 201) {
            throw NetworkException(
              decoded['message'] ?? 'API Error $statusInt',
              statusCode: statusInt,
            );
          }
        }
      }
      return decoded;
    } else {
      final isLoginAttempt =
          endpoint != null && endpoint.contains(ApiEndpoints.login);
      if (response.statusCode == 401 && !isLoginAttempt) {
        unawaited(SessionCleanupService.handleUnauthorizedOnce());
      }
      String message = 'HTTP Error: ${response.statusCode}';
      try {
        final decoded = json.decode(response.body);
        if (decoded is Map) {
          message =
              decoded['message'] ??
              decoded['error'] ??
              decoded['error_description'] ??
              decoded['msg'] ??
              message;
        }
      } catch (_) {}
      throw NetworkException(message, statusCode: response.statusCode);
    }
  }
}
