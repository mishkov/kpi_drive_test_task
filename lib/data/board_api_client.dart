import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../app/config/app_constants.dart';
import '../core/logging/app_logger.dart';
import '../core/network/api_exception.dart';
import '../models/task_item.dart';

class BoardApiClient {
  const BoardApiClient({http.Client? httpClient}) : _httpClient = httpClient;

  final http.Client? _httpClient;

  http.Client get _client => _httpClient ?? http.Client();

  Future<List<TaskItem>> fetchTasks({required DateTimeRangeValue range}) async {
    const path = 'get_mo_indicators';
    final query = {
      'period_start': range.startText,
      'period_end': range.endText,
      'period_key': AppConstants.periodKey,
      'mo_id': '${AppConstants.moId}',
      'auth_user_id': '${AppConstants.authUserId}',
      'behaviour_key': AppConstants.behaviourKey,
      'with_result': 'false',
      'response_fields': AppConstants.responseFields,
    };

    final response = await _sendGet(path: path, query: query);

    final map = _validateResponse(
      response,
      path: path,
      requestFields: query,
    );

    final rows = _extractRows(map);
    return rows
        .cast<Map<String, dynamic>>()
        .map(TaskItem.fromJson)
        .toList(growable: false);
  }

  Future<Map<int, int>> fetchTaskHistoryIds({
    required List<int> taskIds,
    required DateTimeRangeValue range,
  }) async {
    if (taskIds.isEmpty) {
      return const {};
    }

    const path = 'get_indicator_to_mo_data_batch';
    final query = {
      'period_start': range.startText,
      'period_end': range.endText,
      'period_key': AppConstants.periodKey,
      'indicator_to_mo_id': taskIds.join(','),
      'auth_user_id': '${AppConstants.authUserId}',
      'with_result': 'false',
      'response_fields': 'indicator_to_mo_id,indicator_to_mo_hst_id',
    };

    final response = await _sendGet(path: path, query: query);
    final map = _validateResponse(
      response,
      path: path,
      requestFields: query,
    );

    final rows = _extractRows(map);
    final result = <int, int>{};
    for (final row in rows.cast<Map<String, dynamic>>()) {
      final taskId = row['indicator_to_mo_id'] as int?;
      final historyId = row['indicator_to_mo_hst_id'] as int?;
      if (taskId != null && historyId != null) {
        result[taskId] = historyId;
      }
    }

    return result;
  }

  Future<void> saveParent({
    required int taskId,
    required int taskHistoryId,
    required int parentId,
    required DateTimeRangeValue range,
  }) {
    return _saveField(
      taskId: taskId,
      taskHistoryId: taskHistoryId,
      fieldName: 'parent_id',
      fieldValue: '$parentId',
      range: range,
    );
  }

  Future<void> saveOrder({
    required int taskId,
    required int? taskHistoryId,
    required int order,
    required DateTimeRangeValue range,
  }) {
    if (taskHistoryId == null) {
      throw StateError(
        'Swagger requires indicator_to_mo_hst_id for save_indicator_instance_field.',
      );
    }

    return _saveField(
      taskId: taskId,
      taskHistoryId: taskHistoryId,
      fieldName: 'order',
      fieldValue: '$order',
      range: range,
    );
  }

  Future<void> _saveField({
    required int taskId,
    required int taskHistoryId,
    required String fieldName,
    required String fieldValue,
    required DateTimeRangeValue range,
  }) async {
    const path = 'save_indicator_instance_field';
    final fields = {
      'period_start': range.startText,
      'period_end': range.endText,
      'period_key': AppConstants.periodKey,
      'indicator_to_mo_id': '$taskId',
      'indicator_to_mo_hst_id': '$taskHistoryId',
      'auth_user_id': '${AppConstants.authUserId}',
      'field_name': fieldName,
      'field_value': fieldValue,
    };

    final response = await _sendFormData(path: path, fields: fields);

    _validateResponse(
      response,
      path: path,
      requestFields: fields,
    );
  }

  Map<String, String> get _headers => {
    'Authorization': 'Bearer ${AppConstants.bearerToken}',
  };

  Future<http.Response> _sendFormData({
    required String path,
    required Map<String, String> fields,
  }) async {
    AppLogger.info(
      'API request started',
      data: {'path': path, 'method': 'POST', 'fields': fields},
    );

    final request =
        http.MultipartRequest(
            'POST',
            Uri.parse('${AppConstants.apiBaseUrl}/$path'),
          )
          ..headers.addAll(_headers)
          ..fields.addAll(fields);

    try {
      final streamed = await _client.send(request);
      final response = await http.Response.fromStream(streamed);

      AppLogger.info(
        'API response received',
        data: {
          'path': path,
          'statusCode': response.statusCode,
          'body': response.body,
        },
      );

      return response;
    } catch (error, stackTrace) {
      AppLogger.error(
        'API transport failure',
        error: error,
        stackTrace: stackTrace,
        data: {'path': path, 'fields': fields},
      );
      throw ApiException(
        message: 'Сетевой запрос не выполнен.',
        path: path,
        requestFields: fields,
      );
    }
  }

  Future<http.Response> _sendGet({
    required String path,
    required Map<String, String> query,
  }) async {
    AppLogger.info(
      'API request started',
      data: {'path': path, 'method': 'GET', 'query': query},
    );

    final uri = Uri.parse(
      '${AppConstants.apiBaseUrl}/$path',
    ).replace(queryParameters: query);

    try {
      final response = await _client.get(uri, headers: _headers);
      AppLogger.info(
        'API response received',
        data: {
          'path': path,
          'statusCode': response.statusCode,
          'body': response.body,
        },
      );
      return response;
    } catch (error, stackTrace) {
      AppLogger.error(
        'API transport failure',
        error: error,
        stackTrace: stackTrace,
        data: {'path': path, 'query': query},
      );
      throw ApiException(
        message: 'Сетевой запрос не выполнен.',
        path: path,
        requestFields: query,
      );
    }
  }

  Map<String, dynamic> _validateResponse(
    http.Response response, {
    String? path,
    Map<String, String>? requestFields,
  }) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          message: _httpErrorMessage(response),
          path: path,
          statusCode: response.statusCode,
          responseBody: response.body,
          requestFields: requestFields,
        );
      }

      throw ApiException(
        message: 'Не удалось разобрать JSON ответа сервера.',
        path: path,
        statusCode: response.statusCode,
        responseBody: response.body,
        requestFields: requestFields,
      );
    }

    if (decoded is String) {
      throw ApiException(
        message: decoded,
        path: path,
        statusCode: response.statusCode,
        responseBody: response.body,
        requestFields: requestFields,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          message: _httpErrorMessage(response),
          path: path,
          statusCode: response.statusCode,
          responseBody: response.body,
          requestFields: requestFields,
        );
      }

      throw ApiException(
        message: 'Неожиданный формат ответа сервера.',
        path: path,
        statusCode: response.statusCode,
        responseBody: response.body,
        requestFields: requestFields,
      );
    }

    final serverMessages = _extractServerMessages(decoded);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final serverMessage = serverMessages.error ??
          serverMessages.warning ??
          serverMessages.info;
      throw ApiException(
        message: serverMessage ?? _httpErrorMessage(response),
        path: path,
        statusCode: response.statusCode,
        responseBody: response.body,
        requestFields: requestFields,
        serverError: serverMessages.error,
        serverWarning: serverMessages.warning,
        serverInfo: serverMessages.info,
      );
    }

    _ensureSuccess(
      decoded,
      path: path,
      statusCode: response.statusCode,
      responseBody: response.body,
      requestFields: requestFields,
    );

    return decoded;
  }

  List<dynamic> _extractRows(Map<String, dynamic> map) {
    final wrappedRows =
        (map['DATA'] as Map<String, dynamic>?)?['rows'] as List<dynamic>?;
    if (wrappedRows != null) {
      return wrappedRows;
    }

    final directRows = map['rows'] as List<dynamic>?;
    if (directRows != null) {
      return directRows;
    }

    return const [];
  }

  void _ensureSuccess(
    Map<String, dynamic> map, {
    String? path,
    int? statusCode,
    String? responseBody,
    Map<String, String>? requestFields,
  }) {
    if (map['STATUS'] == 'OK') {
      return;
    }

    final messages = _extractServerMessages(map);
    final error = messages.error;
    final warning = messages.warning;
    final info = messages.info;

    throw ApiException(
      message: error?.isNotEmpty == true ? error! : 'Операция не выполнена.',
      path: path,
      statusCode: statusCode,
      responseBody: responseBody,
      requestFields: requestFields,
      serverError: error,
      serverWarning: warning,
      serverInfo: info,
    );
  }

  _ServerMessages _extractServerMessages(Map<String, dynamic> map) {
    final rawMessages = map['MESSAGES'];
    if (rawMessages is! Map<String, dynamic>) {
      return const _ServerMessages();
    }

    return _ServerMessages(
      error: _stringifyServerMessage(rawMessages['error']),
      warning: _stringifyServerMessage(rawMessages['warning']),
      info: _stringifyServerMessage(rawMessages['info']),
    );
  }

  String? _stringifyServerMessage(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is String) {
      final normalized = value.trim();
      return normalized.isEmpty ? null : normalized;
    }

    if (value is Iterable) {
      final parts = value
          .map(_stringifyServerMessage)
          .whereType<String>()
          .where((part) => part.isNotEmpty)
          .toList(growable: false);
      if (parts.isEmpty) {
        return null;
      }

      return parts.join('\n');
    }

    final normalized = value.toString().trim();
    return normalized.isEmpty ? null : normalized;
  }

  String _httpErrorMessage(http.Response response) {
    final body = response.body.trim();
    if (body.isEmpty) {
      return 'Сервер вернул код ${response.statusCode}.';
    }

    return 'Сервер вернул код ${response.statusCode}: $body';
  }
}

class _ServerMessages {
  const _ServerMessages({this.error, this.warning, this.info});

  final String? error;
  final String? warning;
  final String? info;
}

class DateTimeRangeValue {
  DateTimeRangeValue({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  static final _formatter = DateFormat('yyyy-MM-dd');

  String get startText => _formatter.format(start);

  String get endText => _formatter.format(end);
}
