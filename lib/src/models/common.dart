import '../core/json_utils.dart';

/// Standard response wrapper used by many Wayl endpoints.
class WaylResponse<T> {
  /// Creates a typed Wayl response.
  const WaylResponse({required this.data, required this.message});

  /// Parses a typed response using the supplied [parser].
  factory WaylResponse.fromJson(
    JsonMap json,
    T Function(Object? value) parser,
  ) {
    return WaylResponse<T>(
      data: parser(json['data']),
      message: json['message']?.toString() ?? '',
    );
  }

  /// Parsed response data.
  final T data;

  /// Message returned by the API.
  final String message;
}

/// Base query type for paginated Wayl list endpoints.
class PaginationQuery {
  /// Creates a pagination query.
  const PaginationQuery({this.skip, this.take});

  /// Number of records to skip.
  final int? skip;

  /// Maximum number of records to return.
  final int? take;

  /// Converts the query to URL query parameters.
  Map<String, dynamic> toQueryParameters() {
    return <String, dynamic>{
      if (skip != null) 'skip': skip,
      if (take != null) 'take': take,
    };
  }
}
