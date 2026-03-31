import '../core/json_utils.dart';
import 'common.dart';

enum RefundStatus {
  requested('Requested'),
  refunded('Refunded'),
  rejected('Rejected'),
  cancelled('Cancelled');

  const RefundStatus(this.value);

  final String value;

  static RefundStatus? fromValue(String? value) {
    for (final status in values) {
      if (status.value.toLowerCase() == value?.toLowerCase()) {
        return status;
      }
    }

    return null;
  }
}

class CreateRefundRequest {
  const CreateRefundRequest({
    required this.referenceId,
    required this.reason,
    required this.amount,
  });

  final String referenceId;
  final String reason;
  final double amount;

  JsonMap toJson() {
    return <String, dynamic>{
      'referenceId': referenceId,
      'reason': reason,
      'amount': amount,
    };
  }
}

class Refund {
  const Refund({
    required this.id,
    this.reason,
    this.linkId,
    this.referenceId,
    this.amount,
    this.initiatedBy,
    this.status,
  });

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

  final String id;
  final String? reason;
  final String? linkId;
  final String? referenceId;
  final double? amount;
  final String? initiatedBy;
  final RefundStatus? status;
}

class ListRefundsQuery extends PaginationQuery {
  const ListRefundsQuery({
    super.skip,
    super.take,
    this.referenceId,
    this.statuses = const <RefundStatus>{},
  });

  final String? referenceId;
  final Set<RefundStatus> statuses;

  @override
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
