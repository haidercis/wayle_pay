import '../core/json_utils.dart';
import 'common.dart';

/// Status of a refund request.
enum RefundStatus {
  /// Refund has been requested.
  requested('Requested'),

  /// Refund has been completed.
  refunded('Refunded'),

  /// Refund was rejected.
  rejected('Rejected'),

  /// Refund was cancelled.
  cancelled('Cancelled');

  /// Creates a refund status value.
  const RefundStatus(this.value);

  /// Raw API value.
  final String value;

  /// Parses a refund status from an API value.
  static RefundStatus? fromValue(String? value) {
    for (final status in values) {
      if (status.value.toLowerCase() == value?.toLowerCase()) {
        return status;
      }
    }

    return null;
  }
}

/// Request body used to create a refund.
class CreateRefundRequest {
  /// Creates a refund request.
  const CreateRefundRequest({
    required this.referenceId,
    required this.reason,
    required this.amount,
  });

  /// Payment reference to refund.
  final String referenceId;

  /// Merchant reason for the refund.
  final String reason;

  /// Refund amount.
  final double amount;

  /// Converts the request to JSON.
  JsonMap toJson() {
    return <String, dynamic>{
      'referenceId': referenceId,
      'reason': reason,
      'amount': amount,
    };
  }
}

/// Refund returned by the Wayl API.
class Refund {
  /// Creates a refund model.
  const Refund({
    required this.id,
    this.reason,
    this.linkId,
    this.referenceId,
    this.amount,
    this.initiatedBy,
    this.status,
  });

  /// Parses a refund from JSON.
  factory Refund.fromJson(Object? json) {
    final map = mapOrEmpty(json);

    return Refund(
      id: map['id']?.toString() ?? '',
      reason: stringOrNull(map['reason']),
      linkId: stringOrNull(map['linkId']),
      referenceId: stringOrNull(map['referenceId']),
      amount: doubleOrNull(map['amount']),
      initiatedBy: stringOrNull(map['initiatedBy']),
      status: RefundStatus.fromValue(stringOrNull(map['status'])),
    );
  }

  /// Unique refund identifier.
  final String id;

  /// Refund reason.
  final String? reason;

  /// Related payment link ID.
  final String? linkId;

  /// Related payment reference ID.
  final String? referenceId;

  /// Refund amount.
  final double? amount;

  /// Actor who initiated the refund.
  final String? initiatedBy;

  /// Current refund status.
  final RefundStatus? status;
}

/// Query parameters used when listing refunds.
class ListRefundsQuery extends PaginationQuery {
  /// Creates a list-refunds query.
  const ListRefundsQuery({
    super.skip,
    super.take,
    this.referenceId,
    this.statuses = const <RefundStatus>{},
  });

  /// Optional payment reference filter.
  final String? referenceId;

  /// Optional set of refund statuses to filter by.
  final Set<RefundStatus> statuses;

  @override
  /// Converts the query to URL query parameters.
  Map<String, dynamic> toQueryParameters() {
    return <String, dynamic>{
      ...super.toQueryParameters(),
      if (referenceId != null) 'referenceId': referenceId,
      if (statuses.isNotEmpty)
        'statuses': statuses
            .map((status) => status.value)
            .toList(growable: false),
    };
  }
}
