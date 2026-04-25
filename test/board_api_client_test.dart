import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kpi_drive_test_task/core/network/api_exception.dart';
import 'package:kpi_drive_test_task/data/board_api_client.dart';

void main() {
  group('BoardApiClient response validation', () {
    final range = DateTimeRangeValue(
      start: DateTime(2026, 1, 1),
      end: DateTime(2026, 1, 31),
    );

    test(
      'surfaces structured server error before generic HTTP status',
      () async {
      final client = BoardApiClient(
        httpClient: _FakeHttpClient(
          (_) async => http.Response(
            '{"STATUS":"ERROR","MESSAGES":{"error":"Actual server error"}}',
            500,
          ),
        ),
      );

      await expectLater(
        () => client.fetchTaskHistoryIds(
          taskIds: const [1],
          range: range,
        ),
        throwsA(
          isA<ApiException>().having(
            (error) => error.message,
            'message',
            'Actual server error',
          ),
        ),
      );
      },
    );

    test('surfaces array-based server message on HTTP error', () async {
      final client = BoardApiClient(
        httpClient: _FakeHttpClient(
          (_) async => http.Response.bytes(
            utf8.encode(
              '{"MESSAGES":{"error":["Невозможно изменить папку показателя, это приведет к зацикливанию"],"warning":null,"info":null},"DATA":null,"STATUS":"OK"}',
            ),
            400,
            headers: const {'content-type': 'application/json; charset=utf-8'},
          ),
        ),
      );

      await expectLater(
        () => client.fetchTaskHistoryIds(
          taskIds: const [1],
          range: range,
        ),
        throwsA(
          isA<ApiException>().having(
            (error) => error.displayMessage,
            'displayMessage',
            'Невозможно изменить папку показателя, это приведет к зацикливанию',
          ),
        ),
      );
    });

    test('surfaces plain string server response as-is', () async {
      final client = BoardApiClient(
        httpClient: _FakeHttpClient(
          (_) async => http.Response('"Plain server error"', 500),
        ),
      );

      await expectLater(
        () => client.fetchTaskHistoryIds(
          taskIds: const [1],
          range: range,
        ),
        throwsA(
          isA<ApiException>().having(
            (error) => error.message,
            'message',
            'Plain server error',
          ),
        ),
      );
    });
  });
}

class _FakeHttpClient extends http.BaseClient {
  _FakeHttpClient(this._handler);

  final Future<http.Response> Function(http.BaseRequest request) _handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await _handler(request);
    return http.StreamedResponse(
      Stream<List<int>>.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
      reasonPhrase: response.reasonPhrase,
      request: request,
    );
  }
}
