import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_endpoints.dart';

const _tokenKey = 'auth_token';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

class ApiClient {
  late final Dio _dio;

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.addAll([
      _AuthInterceptor(),
      LogInterceptor(
        requestBody: false,
        responseBody: false,
        logPrint: (_) {},
      ),
    ]);
  }

  Future<Response<T>> get<T>(String path, {Map<String, dynamic>? params}) =>
      _dio.get(path, queryParameters: params);

  Future<Response<T>> post<T>(String path, {Object? data}) =>
      _dio.post(path, data: data);

  Future<Response<T>> put<T>(String path, {Object? data}) =>
      _dio.put(path, data: data);

  Future<Response<T>> delete<T>(String path) => _dio.delete(path);

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }
}

class _AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await ApiClient.getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err);
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDio(DioException e) {
    final code = e.response?.statusCode;
    final data = e.response?.data;
    String msg;

    // Prefer explicit server-provided error messages
    if (data is Map) {
      final serverMsg = (data['error'] ?? data['message'] ?? data['detail'])?.toString();
      if (serverMsg != null && serverMsg.isNotEmpty) {
        msg = serverMsg;
        return ApiException(msg, statusCode: code);
      }
    }

    // Friendly fallbacks per HTTP status
    msg = switch (code) {
      400 => 'Invalid request. Please check your input and try again.',
      401 => 'Your session has expired. Please sign in again.',
      403 => 'You do not have permission to perform this action.',
      404 => 'The requested item was not found.',
      409 => 'A conflict occurred — this item may already exist.',
      422 => 'Validation failed. Please check all fields and try again.',
      429 => 'Too many requests. Please wait a moment before retrying.',
      500 => 'A server error occurred. Please try again later.',
      502 || 503 => 'The service is temporarily unavailable. Please try again shortly.',
      _ => e.message ?? 'Network error. Please check your connection.',
    };

    return ApiException(msg, statusCode: code);
  }

  @override
  String toString() => message;
}
