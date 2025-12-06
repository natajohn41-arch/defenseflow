import 'package:flutter/foundation.dart';

enum LogLevel {
  verbose,
  debug,
  info,
  warning,
  error,
  fatal,
}

class AppLogger {
  // Singleton instance
  static final AppLogger _instance = AppLogger._internal();
  factory AppLogger() => _instance;
  AppLogger._internal();

  // Configuration
  static LogLevel _minLogLevel = kDebugMode ? LogLevel.verbose : LogLevel.info;
  static bool _showTimestamp = true;
  static bool _showEmojis = true;
  static bool _showStackTrace = kDebugMode;

  // Set minimum log level
  static void setMinLogLevel(LogLevel level) {
    _minLogLevel = level;
  }

  // Configure logger
  static void configure({
    LogLevel? minLogLevel,
    bool? showTimestamp,
    bool? showEmojis,
    bool? showStackTrace,
  }) {
    if (minLogLevel != null) _minLogLevel = minLogLevel;
    if (showTimestamp != null) _showTimestamp = showTimestamp;
    if (showEmojis != null) _showEmojis = showEmojis;
    if (showStackTrace != null) _showStackTrace = showStackTrace;
  }

  // Main logging method
  static void log(
    String message, {
    LogLevel level = LogLevel.debug,
    String? tag,
    Object? error,
    StackTrace? stackTrace,
    dynamic data,
  }) {
    if (_shouldLog(level)) {
      final formattedMessage = _formatMessage(
        message,
        level: level,
        tag: tag,
        error: error,
        stackTrace: stackTrace,
        data: data,
      );
      _printLog(formattedMessage, level);
    }
  }

  // Convenience methods
  static void verbose(String message, {String? tag, dynamic data}) {
    log(message, level: LogLevel.verbose, tag: tag, data: data);
  }

  static void debug(String message, {String? tag, dynamic data}) {
    log(message, level: LogLevel.debug, tag: tag, data: data);
  }

  static void info(String message, {String? tag, dynamic data}) {
    log(message, level: LogLevel.info, tag: tag, data: data);
  }

  static void warning(String message, {String? tag, Object? error, dynamic data}) {
    log(message, level: LogLevel.warning, tag: tag, error: error, data: data);
  }

  static void error(String message, {String? tag, Object? error, StackTrace? stackTrace, dynamic data}) {
    log(
      message,
      level: LogLevel.error,
      tag: tag,
      error: error,
      stackTrace: stackTrace,
      data: data,
    );
  }

  static void fatal(String message, {String? tag, Object? error, StackTrace? stackTrace, dynamic data}) {
    log(
      message,
      level: LogLevel.fatal,
      tag: tag,
      error: error,
      stackTrace: stackTrace,
      data: data,
    );
  }

  // Network specific logging
  static void network(String message, {String? tag, dynamic data}) {
    log(message, level: LogLevel.debug, tag: tag ?? 'NETWORK', data: data);
  }

  // Database specific logging
  static void database(String message, {String? tag, dynamic data}) {
    log(message, level: LogLevel.debug, tag: tag ?? 'DATABASE', data: data);
  }

  // UI specific logging
  static void ui(String message, {String? tag, dynamic data}) {
    log(message, level: LogLevel.debug, tag: tag ?? 'UI', data: data);
  }

  // Performance logging
  static void performance(String message, {String? tag, Duration? duration}) {
    final durationStr = duration != null ? ' (${duration.inMilliseconds}ms)' : '';
    log('⏱️ $message$durationStr', level: LogLevel.debug, tag: tag ?? 'PERFORMANCE');
  }

  // Helper methods
  static bool _shouldLog(LogLevel level) {
    return level.index >= _minLogLevel.index;
  }

  static String _formatMessage(
    String message, {
    required LogLevel level,
    String? tag,
    Object? error,
    StackTrace? stackTrace,
    dynamic data,
  }) {
    final buffer = StringBuffer();

    // Timestamp
    if (_showTimestamp) {
      final now = DateTime.now();
      final time = '${now.hour.toString().padLeft(2, '0')}:'
          '${now.minute.toString().padLeft(2, '0')}:'
          '${now.second.toString().padLeft(2, '0')}';
      buffer.write('[$time] ');
    }

    // Level emoji and name
    if (_showEmojis) {
      buffer.write('${_getLevelEmoji(level)} ');
    }
    buffer.write('[${_getLevelName(level)}] ');

    // Tag
    if (tag != null && tag.isNotEmpty) {
      buffer.write('[$tag] ');
    }

    // Message
    buffer.write(message);

    // Error
    if (error != null) {
      buffer.write('\nError: $error');
    }

    // Data
    if (data != null) {
      buffer.write('\nData: $data');
    }

    // Stack trace
    if (_showStackTrace && stackTrace != null) {
      buffer.write('\nStackTrace:\n$stackTrace');
    } else if (_showStackTrace && level.index >= LogLevel.error.index) {
      buffer.write('\nStackTrace:\n${StackTrace.current}');
    }

    return buffer.toString();
  }

  static void _printLog(String message, LogLevel level) {
    switch (level) {
      case LogLevel.error:
      case LogLevel.fatal:
        debugPrint(message);
        break;
      default:
        if (kDebugMode) {
          print(message);
        }
    }
  }

  static String _getLevelEmoji(LogLevel level) {
    switch (level) {
      case LogLevel.verbose:
        return '📝';
      case LogLevel.debug:
        return '🔧';
      case LogLevel.info:
        return 'ℹ️';
      case LogLevel.warning:
        return '⚠️';
      case LogLevel.error:
        return '❌';
      case LogLevel.fatal:
        return '💀';
    }
  }

  static String _getLevelName(LogLevel level) {
    switch (level) {
      case LogLevel.verbose:
        return 'VERBOSE';
      case LogLevel.debug:
        return 'DEBUG';
      case LogLevel.info:
        return 'INFO';
      case LogLevel.warning:
        return 'WARNING';
      case LogLevel.error:
        return 'ERROR';
      case LogLevel.fatal:
        return 'FATAL';
    }
  }

  // Log an object's properties
  static void inspect(Object object, {String? tag}) {
    if (!_shouldLog(LogLevel.debug)) return;
    
    final buffer = StringBuffer();
    buffer.writeln('🔍 INSPECT ${object.runtimeType}');
    
    try {
      final properties = _getObjectProperties(object);
      for (final entry in properties.entries) {
        buffer.writeln('  ${entry.key}: ${entry.value}');
      }
    } catch (e) {
      buffer.writeln('  Could not inspect object: $e');
    }
    
    log(buffer.toString(), level: LogLevel.debug, tag: tag ?? 'INSPECT');
  }

  static Map<String, dynamic> _getObjectProperties(Object object) {
    final result = <String, dynamic>{};
    
    try {
      final mirror = reflect(object);
      mirror.type.declarations.forEach((symbol, declaration) {
        if (declaration is VariableMirror && !declaration.isPrivate) {
          final key = MirrorSystem.getName(symbol);
          final value = mirror.getField(symbol).reflectee;
          result[key] = value;
        }
      });
    } catch (e) {
      result['error'] = e.toString();
    }
    
    return result;
  }

  // Method execution time measurement
  static T measureExecutionTime<T>(
    String operationName,
    T Function() operation, {
    String? tag,
  }) {
    final stopwatch = Stopwatch()..start();
    try {
      return operation();
    } finally {
      stopwatch.stop();
      performance(
        '$operationName completed',
        tag: tag,
        duration: stopwatch.elapsed,
      );
    }
  }
}