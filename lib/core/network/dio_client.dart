import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'failure.dart';

/// Builds the shared Dio instance for TheMealDB.
///
/// - base URL + timeouts
/// - request/response logging in debug only
/// - an interceptor that turns transport errors into a [Failure]
Dio buildMealDbDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://www.themealdb.com/api/json/v1/1/',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(requestBody: false, responseBody: false),
    );
  }

  dio.interceptors.add(
    InterceptorsWrapper(
      onError: (error, handler) {
        handler.reject(
          DioException(
            requestOptions: error.requestOptions,
            error: _toFailure(error),
            type: error.type,
            response: error.response,
          ),
        );
      },
    ),
  );

  return dio;
}

Failure _toFailure(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const Failure('The connection timed out. Please try again.');
    case DioExceptionType.connectionError:
      return const Failure('No internet connection.');
    case DioExceptionType.badResponse:
      final code = error.response?.statusCode;
      return Failure('Server error${code != null ? ' ($code)' : ''}.');
    default:
      return const Failure('Something went wrong while loading recipes.');
  }
}
