import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../constants/api_constants.dart';
import '../utils/app_logger.dart';
import 'api_interceptors.dart';
import 'api_exceptions.dart';

/// API Client - Dio wrapper for HTTP requests with comprehensive logging
class ApiClient {
  late final Dio _dio;

  ApiClient({String? baseUrl}) {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl ?? ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      sendTimeout: ApiConstants.sendTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add logging interceptor
    _dio.interceptors.add(LoggingInterceptor());

    // Add API interceptors for auth headers
    _dio.interceptors.add(ApiInterceptors());

    // Add pretty dio logger for development only
    if (kDebugMode) {
      _dio.interceptors.add(PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
      ));
    }
  }

  Dio get dio => _dio;

  /// GET request with logging
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    final startTime = DateTime.now();
    AppLogger.apiRequestStart('GET', path);

    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );

      final duration = DateTime.now().difference(startTime);
      AppLogger.apiRequestSuccess('GET', path, response.statusCode ?? -1,
          responseBody: response.data);
      AppLogger.debug(
          'API', '⏱️  GET $path completed in ${duration.inMilliseconds}ms');

      return response;
    } on DioException catch (e) {
      AppLogger.apiRequestError('GET', path, e,
          statusCode: e.response?.statusCode, response: e.response?.data);
      throw _handleDioError(e);
    } catch (e, stackTrace) {
      AppLogger.error('API', 'Unexpected error in GET $path',
          error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// POST request with logging
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    final startTime = DateTime.now();
    if (data is Map<String, dynamic>) {
      AppLogger.apiRequestStart('POST', path, data: data);
    } else {
      AppLogger.apiRequestStart('POST', path);
    }

    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      final duration = DateTime.now().difference(startTime);
      AppLogger.apiRequestSuccess('POST', path, response.statusCode ?? -1,
          responseBody: response.data);
      AppLogger.debug(
          'API', '⏱️  POST $path completed in ${duration.inMilliseconds}ms');

      return response;
    } on DioException catch (e) {
      AppLogger.apiRequestError('POST', path, e,
          statusCode: e.response?.statusCode, response: e.response?.data);
      throw _handleDioError(e);
    } catch (e, stackTrace) {
      AppLogger.error('API', 'Unexpected error in POST $path',
          error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// PUT request with logging
  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    final startTime = DateTime.now();
    if (data is Map<String, dynamic>) {
      AppLogger.apiRequestStart('PUT', path, data: data);
    } else {
      AppLogger.apiRequestStart('PUT', path);
    }

    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      final duration = DateTime.now().difference(startTime);
      AppLogger.apiRequestSuccess('PUT', path, response.statusCode ?? -1,
          responseBody: response.data);
      AppLogger.debug(
          'API', '⏱️  PUT $path completed in ${duration.inMilliseconds}ms');

      return response;
    } on DioException catch (e) {
      AppLogger.apiRequestError('PUT', path, e,
          statusCode: e.response?.statusCode, response: e.response?.data);
      throw _handleDioError(e);
    } catch (e, stackTrace) {
      AppLogger.error('API', 'Unexpected error in PUT $path',
          error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// DELETE request with logging
  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    final startTime = DateTime.now();
    if (data is Map<String, dynamic>) {
      AppLogger.apiRequestStart('DELETE', path, data: data);
    } else {
      AppLogger.apiRequestStart('DELETE', path);
    }

    try {
      final response = await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );

      final duration = DateTime.now().difference(startTime);
      AppLogger.apiRequestSuccess('DELETE', path, response.statusCode ?? -1,
          responseBody: response.data);
      AppLogger.debug(
          'API', '⏱️  DELETE $path completed in ${duration.inMilliseconds}ms');

      return response;
    } on DioException catch (e) {
      AppLogger.apiRequestError('DELETE', path, e,
          statusCode: e.response?.statusCode, response: e.response?.data);
      throw _handleDioError(e);
    } catch (e, stackTrace) {
      AppLogger.error('API', 'Unexpected error in DELETE $path',
          error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  /// Handle Dio errors and convert to custom exceptions with detailed logging
  ApiException _handleDioError(DioException error) {
    AppLogger.debug('API', 'Handling DioException: ${error.type}');

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        AppLogger.warning(
            'API', 'Connection timeout to ${error.requestOptions.uri}');
        return ApiException(
            'Request timed out. The server took too long to respond.');

      case DioExceptionType.sendTimeout:
        AppLogger.warning('API',
            'Send timeout: Failed to send request to ${error.requestOptions.uri}');
        return ApiException('Request timed out while sending data.');

      case DioExceptionType.receiveTimeout:
        AppLogger.warning('API',
            'Receive timeout: No response from ${error.requestOptions.uri}');
        return ApiException('Request timed out while waiting for response.');

      case DioExceptionType.connectionError:
        // Connection error can be: server not running, actual network issue, or CORS
        // Provide a more helpful message that suggests checking the server
        final uri = error.requestOptions.uri;
        AppLogger.error(
            'API', 'Connection error: Cannot reach $uri. Server may be down.');

        // Check for specific error conditions
        if (error.error != null) {
          final errorMsg = error.error.toString();
          if (errorMsg.contains('Connection refused') ||
              errorMsg.contains('errno = 111')) {
            return ApiException(
                'Server is not running. Please start the backend server at ${_dio.options.baseUrl}.');
          }
          if (errorMsg.contains('Failed host lookup') ||
              errorMsg.contains('errno = 8')) {
            return ApiException(
                'Cannot resolve server address. Check your internet connection.');
          }
          if (errorMsg.contains('Network is unreachable') ||
              errorMsg.contains('errno = 101')) {
            return ApiException(
                'Network is unreachable. Please check your internet connection.');
          }
        }

        return ApiException(
            'Cannot connect to server at ${_dio.options.baseUrl}.\n'
            'Ensure the backend server is running.');

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final uri = error.requestOptions.uri;

        // Try to extract meaningful error message from response
        String? message;
        dynamic responseData = error.response?.data;

        if (responseData is Map) {
          message = responseData['error'] ??
              responseData['message'] ??
              responseData['error_description'];
        }

        message ??= error.response?.statusMessage ?? 'Server error occurred';

        AppLogger.warning('API',
            'Bad response from $uri | Status: $statusCode | Message: $message');

        if (statusCode == 400) {
          return ApiException('Invalid request: $message');
        } else if (statusCode == 401) {
          AppLogger.authError('API', 'Unauthorized access to $uri');
          return UnauthorizedException(message);
        } else if (statusCode == 403) {
          return ApiException(
              'Access denied. You don\'t have permission to access this resource.');
        } else if (statusCode == 404) {
          return ApiException(
              'The requested resource was not found on the server.');
        } else if (statusCode == 422) {
          return ApiException('Validation error: $message');
        } else if (statusCode != null && statusCode >= 500) {
          return ApiException(
              'Server error (HTTP $statusCode). The server encountered an error processing your request.');
        }
        return ApiException(message);

      case DioExceptionType.cancel:
        AppLogger.debug(
            'API', 'Request to ${error.requestOptions.uri} was cancelled');
        return ApiException('Request was cancelled.');

      case DioExceptionType.badCertificate:
        AppLogger.error(
            'API', 'Bad certificate for ${error.requestOptions.uri}');
        return ApiException(
            'Security certificate error. The server\'s certificate is invalid.');

      case DioExceptionType.unknown:
        // Unknown errors often include the actual issue
        final errorMsg = error.message ?? 'Unknown error';
        AppLogger.error(
            'API', 'Unknown error for ${error.requestOptions.uri}: $errorMsg');

        if (errorMsg.contains('Connection refused') ||
            errorMsg.contains('Failed host lookup')) {
          return ApiException(
              'Cannot connect to server. Please ensure the backend server is running at ${_dio.options.baseUrl}');
        }
        if (errorMsg.contains('XMLHttpRequest')) {
          return ApiException(
              'Network error. Please check if CORS is enabled on the server.');
        }
        return ApiException('An unexpected error occurred: $errorMsg');
    }
  }
}

/// Custom logging interceptor for API requests
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.debug('API_INTERCEPTOR',
        '→ ${options.method} ${options.uri.path} | Headers: ${_sanitizeHeaders(options.headers)}');
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    AppLogger.debug('API_INTERCEPTOR',
        '← ${response.requestOptions.method} ${response.requestOptions.uri.path} | Status: ${response.statusCode}');
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.error(
      'API_INTERCEPTOR',
      '✗ ${err.requestOptions.method} ${err.requestOptions.uri.path} | Error: ${err.type}',
      error: err.error,
    );
    super.onError(err, handler);
  }

  Map<String, dynamic> _sanitizeHeaders(Map<String, dynamic> headers) {
    final sanitized = Map<String, dynamic>.from(headers);
    if (sanitized.containsKey('authorization')) {
      sanitized['authorization'] = '***REDACTED***';
    }
    return sanitized;
  }
}
