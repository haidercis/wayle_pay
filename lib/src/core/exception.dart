class WaylValidationError {
  const WaylValidationError({
    this.code,
    this.path = const <String>[],
    required this.message,
  });

  factory WaylValidationError.fromJson(Map<String, dynamic> json) {
    final rawPath = json['path'];
    final path = rawPath is List
        ? rawPath.map((part) => part.toString()).toList(growable: false)
        : const <String>[];

    return WaylValidationError(
      code: json['code']?.toString(),
      path: path,
      message: json['message']?.toString() ?? 'Validation error',
    );
  }

  final String? code;
  final List<String> path;
  final String message;

  @override
  String toString() {
    if (path.isEmpty) {
      return message;
    }

    return '${path.join('.')}: $message';
  }
}

class WaylApiException implements Exception {
  const WaylApiException({
    required this.message,
    this.statusCode,
    this.errors = const <WaylValidationError>[],
    this.responseBody,
  });

  final String message;
  final int? statusCode;
  final List<WaylValidationError> errors;
  final String? responseBody;

  @override
  String toString() {
    final buffer = StringBuffer('WaylApiException');

    if (statusCode != null) {
      buffer.write('($statusCode)');
    }

    buffer.write(': $message');

    if (errors.isNotEmpty) {
      buffer.write(' [${errors.join(', ')}]');
    }

    return buffer.toString();
  }
}
