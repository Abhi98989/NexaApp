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
  static Completer<bool>? _refreshLock;

  /// Returns true only when [url] targets the configured API host over HTTPS
  /// (or HTTP in non-release mode for custom/local dev servers only).
  static bool isTrustedApiHost(String url, {String? customBaseUrl}) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.host.isEmpty) return false;
    final apiHost = Uri.parse(ApiEndpoints.baseUrl).host;
    final isLocalDevHost =
        uri.host == 'localhost' ||
        uri.host == '127.0.0.1' ||
        uri.host == '10.0.2.2';
    final isHttps = uri.scheme.toLowerCase() == 'https';
    final isHttp = uri.scheme.toLowerCase() == 'http';

    if (uri.host == apiHost || uri.host == 'edu.thenexaedu.com') {
      return isHttps || (!kReleaseMode && isHttp && isLocalDevHost);
    }
    if (!kReleaseMode && customBaseUrl != null && customBaseUrl.isNotEmpty) {
      final customUri = Uri.tryParse(customBaseUrl);
      final customHost = customUri?.host;
      if (customHost != null &&
          customHost.isNotEmpty &&
          uri.host == customHost &&
          (isHttps || isHttp)) {
        return true;
      }
    }
    return false;
  }

  /// Synchronously builds auth headers for trusted API image/media requests
  /// (e.g. CachedNetworkImage fetching authenticated `/api/v1/uploads/...` files).
  static Map<String, String>? getAuthHeadersSync(String? url) {
    if (url == null || url.isEmpty) return null;
    final customBase = kReleaseMode
        ? null
        : LocalStorage().getDataSync('baseUrl')?.toString().trim();
    if (!isTrustedApiHost(url, customBaseUrl: customBase)) return null;

    final secure = SecureStorageService();
    final savedCookies = secure.read('saved_cookies');
    final token = [
      secure.read('nexa_refresh_token'),
      secure.read('token'),
      secure.read('nexa_access_token'),
      secure.read('nexa_session'),
    ].firstWhere((v) => v != null && v.isNotEmpty, orElse: () => null);

    String cookieHeader = '';
    if (savedCookies != null && savedCookies.isNotEmpty) {
      cookieHeader = savedCookies;
    } else if (token != null) {
      cookieHeader = 'nexa_refresh_token=$token; nexa_access_token=$token; nexa_session=$token';
    }

    if (token == null && cookieHeader.isEmpty) return null;
    return {
      if (token != null) 'Authorization': 'Bearer $token',
      if (cookieHeader.isNotEmpty) 'Cookie': cookieHeader,
    };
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
            await readSecure('nexa_refresh_token'),
            await readSecure('token'),
            await readSecure('nexa_access_token'),
            await readSecure('nexa_session'),
          ])
        : null;

    String cookieHeader = '';
    if (savedCookies != null && savedCookies.isNotEmpty) {
      cookieHeader = savedCookies;
    } else if (token != null) {
      cookieHeader = 'nexa_refresh_token=$token; nexa_access_token=$token; nexa_session=$token';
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
    final primaryToken =
        cookieJar['nexa_access_token'] ?? cookieJar['nexa_session'];
    if (primaryToken != null && primaryToken.isNotEmpty) {
      await _secureStorage.write('token', primaryToken);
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

  Future<http.Response> _sendRequest(
    String url,
    String method,
    Map<String, String> headers,
    dynamic data,
  ) {
    final uri = Uri.parse(url);
    final body = data != null ? json.encode(data) : null;
    switch (method.toUpperCase()) {
      case 'POST':
        return http
            .post(uri, headers: headers, body: body)
            .timeout(const Duration(seconds: 15));
      case 'PUT':
        return http
            .put(uri, headers: headers, body: body)
            .timeout(const Duration(seconds: 15));
      case 'PATCH':
        return http
            .patch(uri, headers: headers, body: body)
            .timeout(const Duration(seconds: 15));
      case 'DELETE':
        return http
            .delete(uri, headers: headers)
            .timeout(const Duration(seconds: 15));
      default:
        return http
            .get(uri, headers: headers)
            .timeout(const Duration(seconds: 15));
    }
  }

  Future<bool> _tryRefreshSession() async {
    if (_refreshLock != null) return _refreshLock!.future;
    final lock = Completer<bool>();
    _refreshLock = lock;
    var ok = false;
    try {
      final refreshUrl = await buildUrl(ApiEndpoints.refresh);
      final headers = await getHeaders(url: refreshUrl);
      if (!headers.containsKey('Authorization') &&
          !headers.containsKey('Cookie')) {
        return false;
      }
      final res = await http
          .post(Uri.parse(refreshUrl), headers: headers)
          .timeout(const Duration(seconds: 8));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        if (isTrustedApiHost(refreshUrl, customBaseUrl: getCustomBaseUrl())) {
          await processSetCookie(res.headers['set-cookie']);
        }
        try {
          final decoded = json.decode(res.body);
          final data = decoded is Map<String, dynamic> ? decoded['data'] : null;
          final refreshedToken = data is Map
              ? (data['token'] ?? data['refreshToken'] ?? data['accessToken'])
                  ?.toString()
              : null;
          final newRefreshToken = data is Map
              ? (data['refreshToken'] ?? data['token'])?.toString()
              : null;
          if (refreshedToken != null && refreshedToken.isNotEmpty) {
            await _secureStorage.write('token', refreshedToken);
            await _secureStorage.write('nexa_access_token', refreshedToken);
            await _secureStorage.write('nexa_session', refreshedToken);
          }
          if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
            await _secureStorage.write('nexa_refresh_token', newRefreshToken);
          }
        } catch (_) {}
        ok = true;
      }
      return ok;
    } catch (_) {
      return false;
    } finally {
      if (!lock.isCompleted) lock.complete(ok);
      _refreshLock = null;
    }
  }

  Future<ApiResponse<dynamic>> request(
    String endpoint, {
    String method = 'GET',
    dynamic data,
  }) async {
    try {
      final url = await buildUrl(endpoint);
      var headers = await getHeaders(url: url);
      if (kDebugMode) {
        log('THttpHelper Request: [$method] $url');
      }

      var response = await _sendRequest(url, method, headers, data);
      final isAuthLifecycleEndpoint =
          endpoint.contains(ApiEndpoints.login) ||
          endpoint.contains(ApiEndpoints.logout) ||
          endpoint.contains(ApiEndpoints.refresh);
      if (response.statusCode == 401 && !isAuthLifecycleEndpoint) {
        if (await _tryRefreshSession()) {
          headers = await getHeaders(url: url);
          response = await _sendRequest(url, method, headers, data);
        }
      }

      if (isTrustedApiHost(url, customBaseUrl: getCustomBaseUrl())) {
        await processSetCookie(response.headers['set-cookie']);
      }

      final hadAuthHeaders =
          headers.containsKey('Authorization') || headers.containsKey('Cookie');
      final result = handleResponse(
        response,
        endpoint: endpoint,
        hadAuthHeaders: hadAuthHeaders,
      );
      return ApiResponse.success(result, statusCode: response.statusCode);
    } on SocketException {
      return const ApiResponse.failure(
        'No internet connection. Please check your network.',
      );
    } on TimeoutException {
      return const ApiResponse.failure('Connection timeout. Please try again.');
    } on NetworkException catch (e) {
      return ApiResponse.failure(e.message, statusCode: e.statusCode);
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

  /// Sends a POST request using pre-resolved [url] and [headers] (e.g. fire-and-forget logout).
  Future<void> postWithHeaders(
    String url, {
    required Map<String, String> headers,
  }) async {
    await http
        .post(Uri.parse(url), headers: headers)
        .timeout(const Duration(seconds: 5));
  }

  Future<ApiResponse<dynamic>> uploadFile(
    String endpoint,
    String filePath, {
    String fieldName = 'file',
    Map<String, String>? fields,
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
      if (fields != null && fields.isNotEmpty) {
        request.fields.addAll(fields);
      }
      request.files.add(await http.MultipartFile.fromPath(fieldName, filePath));

      var streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );
      var response = await http.Response.fromStream(
        streamedResponse,
      ).timeout(const Duration(seconds: 60));

      final hadAuthHeaders =
          rawHeaders.containsKey('Authorization') ||
          rawHeaders.containsKey('Cookie');

      if (response.statusCode == 401 && hadAuthHeaders) {
        final refreshed = await _tryRefreshSession();
        if (refreshed) {
          final retryHeaders = await getHeaders(url: url);
          retryHeaders.remove('Content-Type');
          final retryRequest = http.MultipartRequest('POST', Uri.parse(url));
          retryRequest.headers.addAll(retryHeaders);
          if (fields != null && fields.isNotEmpty) {
            retryRequest.fields.addAll(fields);
          }
          retryRequest.files.add(
            await http.MultipartFile.fromPath(fieldName, filePath),
          );
          streamedResponse = await retryRequest.send().timeout(
            const Duration(seconds: 60),
          );
          response = await http.Response.fromStream(
            streamedResponse,
          ).timeout(const Duration(seconds: 60));
        }
      }

      if (isTrustedApiHost(url, customBaseUrl: getCustomBaseUrl())) {
        await processSetCookie(response.headers['set-cookie']);
      }

      final result = handleResponse(
        response,
        endpoint: endpoint,
        hadAuthHeaders: hadAuthHeaders,
      );
      return ApiResponse.success(result, statusCode: response.statusCode);
    } on SocketException {
      return const ApiResponse.failure(
        'No internet connection. Please check your network.',
      );
    } on TimeoutException {
      return const ApiResponse.failure('Connection timeout. Please try again.');
    } on NetworkException catch (e) {
      return ApiResponse.failure(e.message, statusCode: e.statusCode);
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
      var response = await http
          .get(Uri.parse(url), headers: rawHeaders)
          .timeout(const Duration(seconds: 30));

      final hadAuthHeaders =
          rawHeaders.containsKey('Authorization') ||
          rawHeaders.containsKey('Cookie');
      if (response.statusCode == 401 && hadAuthHeaders) {
        final refreshed = await _tryRefreshSession();
        if (refreshed) {
          final retryHeaders = await getHeaders(url: url);
          retryHeaders.remove('Content-Type');
          retryHeaders['Accept'] = '*/*';
          response = await http
              .get(Uri.parse(url), headers: retryHeaders)
              .timeout(const Duration(seconds: 30));
        }
      }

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
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse.failure(e.toString());
    }
  }

  dynamic handleResponse(
    http.Response response, {
    String? endpoint,
    bool hadAuthHeaders = true,
  }) {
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
      if (response.statusCode == 401 && !isLoginAttempt && hadAuthHeaders) {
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
