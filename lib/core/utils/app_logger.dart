import 'package:flutter/foundation.dart';
import 'dart:developer' as developer;

/// Log level for filtering messages
enum LogLevel {
  debug,
  info,
  warning,
  error,
}

/// Structured Logger for Pingoo College App
/// Provides consistent, searchable logs across the application
class AppLogger {
  /// Enable/disable logging globally
  static bool enabled = kDebugMode;

  /// Minimum log level to display
  static LogLevel minLevel = LogLevel.debug;

  /// App tag for filtering logs
  static const String _tag = 'PingooCollege';

  /// Log format: [TAG] [LEVEL] [Flow] Message
  static String _format(LogLevel level, String flow, String message) {
    final levelStr = level.name.toUpperCase();
    final timestamp = DateTime.now().toIso8601String().substring(11, 23);
    return '[$timestamp] [$_tag] [$levelStr] [$flow] $message';
  }

  /// Internal log method
  static void _log(LogLevel level, String flow, String message,
      {Object? error, StackTrace? stackTrace}) {
    if (!enabled) return;
    if (level.index < minLevel.index) return;

    final formattedMessage = _format(level, flow, message);

    switch (level) {
      case LogLevel.debug:
      case LogLevel.info:
        debugPrint(formattedMessage);
        break;
      case LogLevel.warning:
        debugPrint('⚠️  $formattedMessage');
        break;
      case LogLevel.error:
        debugPrint('🔴 $formattedMessage');
        if (error != null) {
          debugPrint('   Error: $error');
        }
        if (stackTrace != null) {
          debugPrint('   Stack trace:');
          debugPrint(stackTrace.toString());
        }
        break;
    }

    // Also log to devtools console
    if (kDebugMode) {
      developer.log(
        message,
        name: _tag,
        level: level.index * 100, // Convert to priority level
        time: DateTime.now(),
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Debug level log - detailed info for debugging
  static void debug(String flow, String message) {
    _log(LogLevel.debug, flow, message);
  }

  /// Info level log - general information
  static void info(String flow, String message) {
    _log(LogLevel.info, flow, message);
  }

  /// Warning level log - something unexpected but not fatal
  static void warning(String flow, String message, {Object? error}) {
    _log(LogLevel.warning, flow, message, error: error);
  }

  /// Error level log - something went wrong
  static void error(String flow, String message,
      {Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.error, flow, message, error: error, stackTrace: stackTrace);
  }

  // ============== Flow-specific logging helpers ==============

  /// Log API request start
  static void apiRequestStart(String method, String endpoint,
      {Map<String, dynamic>? data}) {
    final dataStr = data != null ? ' | Data: ${_sanitize(data)}' : '';
    debug('API', '➡️  REQUEST START: $method $endpoint$dataStr');
  }

  /// Log API request success
  static void apiRequestSuccess(String method, String endpoint, int statusCode,
      {dynamic responseBody}) {
    final bodyStr =
        responseBody != null ? ' | Response: ${_sanitize(responseBody)}' : '';
    info('API',
        '✅ REQUEST SUCCESS: $method $endpoint | Status: $statusCode$bodyStr');
  }

  /// Log API request failure
  static void apiRequestError(String method, String endpoint, Object apiError,
      {int? statusCode, dynamic response}) {
    final responseStr =
        response != null ? ' | Response: ${_sanitize(response)}' : '';
    error('API',
        '❌ REQUEST FAILED: $method $endpoint | Status: ${statusCode ?? "N/A"}$responseStr',
        error: apiError);
  }

  /// Log authentication flow
  static void auth(String action, String message) {
    info('AUTH', '🔐 $action: $message');
  }

  /// Log authentication error
  static void authError(String action, String message,
      {Object? error, StackTrace? stackTrace}) {
    // Use the static error method directly
    _log(LogLevel.error, 'AUTH', '❌ $action: $message',
        error: error, stackTrace: stackTrace);
  }

  /// Log navigation
  static void navigation(String from, String to) {
    info('NAVIGATE', '📍 $from → $to');
  }

  /// Log state change
  static void stateChange(Object provider, String state,
      {Map<String, dynamic>? details}) {
    final detailsStr =
        details != null ? ' | Details: ${_sanitize(details)}' : '';
    debug('STATE', '🔄 ${provider.runtimeType}: $state$detailsStr');
  }

  /// Log user action
  static void userAction(String screen, String action) {
    info('USER', '👆 $screen: $action');
  }

  /// Sanitize sensitive data from logs
  static String _sanitize(dynamic data) {
    if (data is Map<String, dynamic>) {
      return _sanitizeMap(data).toString();
    }
    if (data is List) {
      return _sanitizeList(data).toString();
    }
    return data.toString();
  }

  static Map<String, dynamic> _sanitizeMap(Map<String, dynamic> data) {
    final sanitized = Map<String, dynamic>.from(data);
    const sensitiveKeys = ['password', 'token', 'secret', 'credit_card', 'ssn'];

    for (final key in sensitiveKeys) {
      if (sanitized.containsKey(key)) {
        sanitized[key] = '***REDACTED***';
      }
    }

    // Limit response size for readability
    final result = <String, dynamic>{};
    int count = 0;
    const maxItems = 20;

    for (final entry in sanitized.entries) {
      if (count >= maxItems) {
        result['...'] = '${sanitized.length - maxItems} more items';
        break;
      }
      result[entry.key] = entry.value;
      count++;
    }

    return result;
  }

  /// Sanitize list data
  static List<dynamic> _sanitizeList(List<dynamic> data) {
    if (data.length <= 5) return data;
    return [...data.sublist(0, 5), '... ${data.length - 5} more items'];
  }

  /// Log feature flow start
  static void flowStart(String feature, String flow) {
    info('FLOW', '▶️  [$feature] $flow - START');
  }

  /// Log feature flow end
  static void flowEnd(String feature, String flow, {bool success = true}) {
    info('FLOW', '${success ? '✅' : '❌'} [$feature] $flow - END');
  }

  /// Log feature flow step
  static void flowStep(String feature, String step) {
    debug('FLOW', '  → [$feature] $step');
  }
}

/// Extension to easily add logging to any class
mixin Loggable {
  String get loggerTag => runtimeType.toString();

  void logDebug(String message) {
    AppLogger.debug(loggerTag, message);
  }

  void logInfo(String message) {
    AppLogger.info(loggerTag, message);
  }

  void logWarning(String message, {Object? error}) {
    AppLogger.warning(loggerTag, message, error: error);
  }

  void logError(String message, {Object? error, StackTrace? stackTrace}) {
    AppLogger.error(loggerTag, message, error: error, stackTrace: stackTrace);
  }
}
