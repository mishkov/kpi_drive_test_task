class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.path,
    this.statusCode,
    this.responseBody,
    this.requestFields,
    this.serverError,
    this.serverWarning,
    this.serverInfo,
  });

  final String message;
  final String? path;
  final int? statusCode;
  final String? responseBody;
  final Map<String, String>? requestFields;
  final String? serverError;
  final String? serverWarning;
  final String? serverInfo;

  String get displayMessage {
    final parts = <String>[message];

    if (serverError != null &&
        serverError!.isNotEmpty &&
        serverError != message) {
      parts.add('Ошибка сервера: $serverError');
    }

    if (serverWarning != null && serverWarning!.isNotEmpty) {
      parts.add('Предупреждение: $serverWarning');
    }

    if (serverInfo != null && serverInfo!.isNotEmpty) {
      parts.add('Инфо: $serverInfo');
    }

    return parts.join('\n');
  }

  Map<String, Object?> get diagnostics => {
    'message': message,
    'path': path,
    'statusCode': statusCode,
    'serverError': serverError,
    'serverWarning': serverWarning,
    'serverInfo': serverInfo,
    'requestFields': requestFields,
    'responseBody': responseBody,
  };

  @override
  String toString() => displayMessage;
}
