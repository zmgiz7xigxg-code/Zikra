/// @author Abdelaziz Salah
/// DioHelper (basic): GET / POST / PATCH / DELETE
library;

import 'dart:async';
import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Put these in your project (adjust as needed)
/// - baseUrl: your backend base url
/// - CacheHelper.getData(key: 'token') returns saved token (String?)
import 'constants_and_endpoints.dart';
import '../Cache_Helper/cache_helper.dart';

class DioHelper {
  static late final Dio dio;

  /// Optional: call once at app startup
  static void init() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        receiveDataWhenStatusError: true,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final ok = await _hasInternet();
          if (!ok) {
            return handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
                error: 'No Internet Connection',
              ),
            );
          }

          // Attach token if available (Bearer)
          final token = CacheHelper.getData(key: 'token');
          if (token is String && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          // Default content-type (override per-request if you want)
          options.headers.putIfAbsent(
            'Content-Type',
            () => 'application/json; charset=utf-8',
          );

          return handler.next(options);
        },
      ),
    );
    print('DioHelper initialized with baseUrl: $baseUrl');
  }

  static Future<bool> _hasInternet() async {
    final result = await Connectivity().checkConnectivity();
    return result.contains(ConnectivityResult.wifi) ||
        result.contains(ConnectivityResult.mobile) ||
        result.contains(ConnectivityResult.ethernet);
  }

  // -------------------------
  // Basic HTTP operations
  // -------------------------

  static Future<Response<T>> get<T>({
    required String path,
    Map<String, dynamic>? query,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return dio.get<T>(
      path,
      queryParameters: query,
      options: options,
      cancelToken: cancelToken,
    );
  }

  static Future<Response<T>> post<T>({
    required String path,
    dynamic data,
    Map<String, dynamic>? query,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return dio.post<T>(
      path,
      data: data,
      queryParameters: query,
      options: options,
      cancelToken: cancelToken,
    );
  }

  static Future<Response<T>> patch<T>({
    required String path,
    dynamic data,
    Map<String, dynamic>? query,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return dio.patch<T>(
      path,
      data: data,
      queryParameters: query,
      options: options,
      cancelToken: cancelToken,
    );
  }

  static Future<Response<T>> delete<T>({
    required String path,
    dynamic data,
    Map<String, dynamic>? query,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return dio.delete<T>(
      path,
      data: data,
      queryParameters: query,
      options: options,
      cancelToken: cancelToken,
    );
  }
}
