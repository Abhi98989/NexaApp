import 'package:dio/dio.dart';
import '../constants/api_endpoints.dart';
import '../storage/local_storage_service.dart';
import '../storage/secure_storage_service.dart';

class DioClient {
  late final Dio _dio;
  final SecureStorageService _storage = SecureStorageService();

  DioClient({String baseUrl = ApiEndpoints.baseUrl}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final session = _storage.read(SecureStorageService.sessionKey);
          if (session != null && session.isNotEmpty) {
            options.headers['Cookie'] = 'nexa_session=$session';
            options.headers['Authorization'] = 'Bearer $session';
          }
          return handler.next(options);
        },
        onResponse: (response, handler) async {
          final setCookie = response.headers['set-cookie'];
          if (setCookie != null && setCookie.isNotEmpty) {
            for (final cookieStr in setCookie) {
              if (cookieStr.contains('nexa_session=')) {
                final match = RegExp(r'nexa_session=([^;]+)').firstMatch(cookieStr);
                if (match != null && match.group(1) != null) {
                  await _storage.write(
                    SecureStorageService.sessionKey,
                    match.group(1)!,
                  );
                }
              }
            }
          }
          return handler.next(response);
        },
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401) {
            await _storage.clearAll();
            final localStorage = LocalStorage();
            await localStorage.removeData('token');
            await localStorage.removeData('nexa_session');
            await localStorage.removeData('nexa_access_token');
            await localStorage.removeData('nexa_refresh_token');
            await localStorage.removeData('saved_cookies');
          }
          return handler.next(error);
        },
      ),
    );
  }

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters, Options? options}) async {
    return await _dio.get(path, queryParameters: queryParameters, options: options);
  }

  Future<Response> post(String path, {dynamic data, Map<String, dynamic>? queryParameters, Options? options}) async {
    return await _dio.post(path, data: data, queryParameters: queryParameters, options: options);
  }

  Future<Response> patch(String path, {dynamic data, Map<String, dynamic>? queryParameters, Options? options}) async {
    return await _dio.patch(path, data: data, queryParameters: queryParameters, options: options);
  }

  Future<Response> delete(String path, {dynamic data, Map<String, dynamic>? queryParameters, Options? options}) async {
    return await _dio.delete(path, data: data, queryParameters: queryParameters, options: options);
  }
}
