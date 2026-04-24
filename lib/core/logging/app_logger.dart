import 'dart:convert';
import 'dart:developer' as developer;

class AppLogger {
  const AppLogger._();

  static void debug(String message, {Map<String, Object?>? data}) {
    _log('DEBUG', message, data: data);
  }

  static void info(String message, {Map<String, Object?>? data}) {
    _log('INFO', message, data: data);
  }

  static void warn(String message, {Map<String, Object?>? data}) {
    _log('WARN', message, data: data);
  }

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? data,
  }) {
    _log('ERROR', message, error: error, stackTrace: stackTrace, data: data);
  }

  static void _log(
    String level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? data,
  }) {
    final payload = <String, Object?>{
      'level': level,
      'message': message,
      if (data != null && data.isNotEmpty) 'data': data,
      if (error != null) 'error': '$error',
    };

    developer.log(
      _pretty(payload),
      name: 'kpi_drive_test_task',
      error: error,
      stackTrace: stackTrace,
    );
  }

  static String _pretty(Map<String, Object?> payload) {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(_sanitize(payload));
  }

  static Object? _sanitize(Object? value) {
    if (value is Map) {
      return {
        for (final entry in value.entries)
          '${entry.key}': _sanitize(entry.value),
      };
    }

    if (value is Iterable) {
      return value.map(_sanitize).toList(growable: false);
    }

    if (value is String && value.length > 4000) {
      return '${value.substring(0, 4000)}...<truncated>';
    }

    return value;
  }
}
