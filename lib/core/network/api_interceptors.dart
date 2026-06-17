import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_logger.dart';

/// API Interceptors - Add auth token and handle errors with detailed logging
class ApiInterceptors extends Interceptor {
  static String? _cachedToken;
  static DateTime? _tokenExpiry;

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    // Add Authorization header if token exists
    final token = await _getValidToken();

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
      final tokenPreview = token.length > 20 ? token.substring(0, 20) : token;
      AppLogger.debug(
          'API_REQUEST', 'Token added to request: $tokenPreview...');
    } else {
      AppLogger.debug('API_REQUEST', 'No token available for request');
    }

    // Log request details
    AppLogger.debug('API_REQUEST',
        '${options.method} ${options.uri.path} | Query: ${options.queryParameters}');

    // Log important headers (sanitized)
    final importantHeaders = <String, dynamic>{
      'Content-Type': options.headers['Content-Type'],
      'Accept': options.headers['Accept'],
      'Authorization':
          options.headers['Authorization'] != null ? '***REDACTED***' : 'None',
    };
    AppLogger.debug('API_REQUEST', 'Headers: $importantHeaders');

    super.onRequest(options, handler);
  }

  /// Get a valid token from storage
  static Future<String?> _getValidToken() async {
    try {
      // Use cached token if still valid
      if (_cachedToken != null &&
          _tokenExpiry != null &&
          DateTime.now().isBefore(_tokenExpiry!)) {
        return _cachedToken;
      }

      // Get token from storage
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token != null && token.isNotEmpty) {
        _cachedToken = token;
        // Cache for 5 minutes
        _tokenExpiry = DateTime.now().add(const Duration(minutes: 5));
        return token;
      }

      return null;
    } catch (e) {
      AppLogger.error('API_INTERCEPTOR', 'Failed to get token from storage',
          error: e);
      return null;
    }
  }

  /// Clear cached token (call after logout)
  static void clearToken() {
    _cachedToken = null;
    _tokenExpiry = null;
    AppLogger.debug('API_INTERCEPTOR', 'Token cache cleared');
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Log response details
    AppLogger.debug('API_RESPONSE',
        '${response.statusCode} ${response.requestOptions.method} ${response.requestOptions.uri.path}');

    // Check if session cookie was set
    final cookies =
        response.headers['set-cookie'] ?? response.headers['Set-Cookie'];
    if (cookies != null && cookies.toString().isNotEmpty) {
      AppLogger.debug(
          'API_RESPONSE', 'Cookies received: ${cookies.length} cookie(s)');
      if (cookies.toString().contains('session=')) {
        AppLogger.auth('SESSION_COOKIE', 'Session cookie received from server');
      }
    }

    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Log error details
    AppLogger.error(
      'API_ERROR',
      '${err.requestOptions.method} ${err.requestOptions.uri.path} | Type: ${err.type} | Status: ${err.response?.statusCode}',
      error: err.error,
    );

    // Log response data if available
    if (err.response?.data != null) {
      AppLogger.debug('API_ERROR', 'Response data: ${err.response?.data}');
    }

    // Handle 401 - Unauthorized (token might be expired)
    if (err.response?.statusCode == 401) {
      AppLogger.authError('UNAUTHORIZED',
          'Request to ${err.requestOptions.uri.path} failed authentication');

      // Clear cached token on 401
      clearToken();
    }

    // Handle 403 - Forbidden
    if (err.response?.statusCode == 403) {
      AppLogger.warning(
          'API_ERROR', 'Forbidden access to ${err.requestOptions.uri.path}');
    }

    // Handle 404 - Not Found
    if (err.response?.statusCode == 404) {
      AppLogger.warning(
          'API_ERROR', 'Resource not found: ${err.requestOptions.uri.path}');
    }

    // Handle 500+ - Server Error
    if (err.response?.statusCode != null && err.response!.statusCode! >= 500) {
      AppLogger.error(
          'API_ERROR', 'Server error at ${err.requestOptions.uri.path}');
    }

    // Handle connection errors
    if (err.type == DioExceptionType.connectionError) {
      AppLogger.error(
          'API_ERROR', 'Connection failed to ${err.requestOptions.uri.host}');
    }

    // Handle timeouts
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      AppLogger.warning(
          'API_ERROR', 'Request timeout for ${err.requestOptions.uri.path}');
    }

    super.onError(err, handler);
  }
}
