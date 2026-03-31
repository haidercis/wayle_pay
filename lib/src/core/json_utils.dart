typedef JsonMap = Map<String, dynamic>;

String? stringOrNull(Object? value) {
  if (value == null) {
    return null;
  }

  return value.toString();
}

int? intOrNull(Object? value) {
  if (value is int) {
    return value;
  }

  if (value is num) {
    return value.toInt();
  }

  if (value is String) {
    return int.tryParse(value);
  }

  return null;
}

double? doubleOrNull(Object? value) {
  if (value is double) {
    return value;
  }

  if (value is num) {
    return value.toDouble();
  }

  if (value is String) {
    return double.tryParse(value);
  }

  return null;
}

bool? boolOrNull(Object? value) {
  if (value is bool) {
    return value;
  }

  if (value is String) {
    switch (value.toLowerCase()) {
      case 'true':
        return true;
      case 'false':
        return false;
    }
  }

  return null;
}

DateTime? dateTimeOrNull(Object? value) {
  final raw = stringOrNull(value);
  if (raw == null || raw.isEmpty) {
    return null;
  }

  return DateTime.tryParse(raw);
}

Uri? uriOrNull(Object? value) {
  final raw = stringOrNull(value);
  if (raw == null || raw.isEmpty) {
    return null;
  }

  return Uri.tryParse(raw);
}

JsonMap mapOrEmpty(Object? value) {
  if (value is JsonMap) {
    return value;
  }

  if (value is Map) {
    return value.map((key, entryValue) => MapEntry(key.toString(), entryValue));
  }

  return <String, dynamic>{};
}

List<T> listOf<T>(Object? value, T Function(Object? item) parser) {
  if (value is! List) {
    return <T>[];
  }

  return value.map<T>(parser).toList(growable: false);
}
