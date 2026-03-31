import '../core/json_utils.dart';

class WaylResponse<T> {
  const WaylResponse({required this.data, required this.message});

  factory WaylResponse.fromJson(
    JsonMap json,
    T Function(Object? value) parser,
  ) {
    return WaylResponse<T>(
      data: parser(json['data']),
      message: json['message']?.toString() ?? '',
    );
  }

  final T data;
  final String message;
}

class PaginationQuery {
  const PaginationQuery({this.skip, this.take});

  final int? skip;
  final int? take;

  Map<String, dynamic> toQueryParameters() {
    return <String, dynamic>{
      if (skip != null) 'skip': skip,
      if (take != null) 'take': take,
    };
  }
}
