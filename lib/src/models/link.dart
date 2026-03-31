import '../core/json_utils.dart';

enum LinkEnvironment {
  live('live'),
  test('test');

  const LinkEnvironment(this.value);

  final String value;
}

enum LinkLineItemType {
  increase('increase'),
  decrease('decrease');

  const LinkLineItemType(this.value);

  final String value;
}

enum LinkStatus {
  created('Created'),
  pending('Pending'),
  processing('Processing'),
  complete('Complete'),
  delivered('Delivered'),
  cancelled('Cancelled'),
  rejected('Rejected'),
  returned('Returned');

  const LinkStatus(this.value);

  final String value;

  static LinkStatus? fromValue(String? value) {
    for (final status in values) {
      if (status.value.toLowerCase() == value?.toLowerCase()) {
        return status;
      }
    }

    return null;
  }
}

class LinkLineItem {
  const LinkLineItem({
    required this.label,
    required this.amount,
    required this.type,
  });

  factory LinkLineItem.fromJson(Object? json) {
    final map = mapOrEmpty(json);

    return LinkLineItem(
      label: map['label']?.toString() ?? '',
      amount: doubleOrNull(map['amount']) ?? 0,
      type: LinkLineItemType.values.firstWhere(
        (itemType) => itemType.value == map['type'],
        orElse: () => LinkLineItemType.increase,
      ),
    );
  }

  final String label;
  final double amount;
  final LinkLineItemType type;

  JsonMap toJson() {
    return <String, dynamic>{
      'label': label,
      'amount': amount,
      'type': type.value,
    };
  }
}

class CreateLinkRequest {
  const CreateLinkRequest({
    required this.referenceId,
    required this.total,
    this.env = LinkEnvironment.live,
    this.currency = 'IQD',
    this.customParameter,
    this.lineItems = const <LinkLineItem>[],
    this.webhookUrl,
    this.webhookSecret,
    this.redirectionUrl,
  });

  final LinkEnvironment env;
  final String referenceId;
  final double total;
  final String currency;
  final String? customParameter;
  final List<LinkLineItem> lineItems;
  final Uri? webhookUrl;
  final String? webhookSecret;
  final Uri? redirectionUrl;

  JsonMap toJson() {
    return <String, dynamic>{
      'env': env.value,
      'referenceId': referenceId,
      'total': total,
      'currency': currency,
      if (customParameter != null) 'customParameter': customParameter,
      if (lineItems.isNotEmpty)
        'lineItem': lineItems
            .map((item) => item.toJson())
            .toList(growable: false),
      if (webhookUrl != null) 'webhookUrl': webhookUrl.toString(),
      if (webhookSecret != null) 'webhookSecret': webhookSecret,
      if (redirectionUrl != null) 'redirectionUrl': redirectionUrl.toString(),
    };
  }
}

class PaymentLink {
  const PaymentLink({
    required this.referenceId,
    required this.id,
    this.customParameter,
    this.code,
    this.total,
    this.currency,
    this.type,
    this.paymentMethod,
    this.status,
    this.completedAt,
    this.createdAt,
    this.updatedAt,
    this.url,
    this.webhookUrl,
    this.redirectionUrl,
  });

  factory PaymentLink.fromJson(Object? json) {
    final map = mapOrEmpty(json);

    return PaymentLink(
      customParameter: stringOrNull(map['customParameter']),
      referenceId: map['referenceId']?.toString() ?? '',
      id: map['id']?.toString() ?? '',
      code: stringOrNull(map['code']),
      total: stringOrNull(map['total']),
      currency: stringOrNull(map['currency']),
      type: stringOrNull(map['type']),
      paymentMethod: stringOrNull(map['paymentMethod']),
      status: LinkStatus.fromValue(stringOrNull(map['status'])),
      completedAt: dateTimeOrNull(map['completedAt']),
      createdAt: dateTimeOrNull(map['createdAt']),
      updatedAt: dateTimeOrNull(map['updatedAt']),
      url: uriOrNull(map['url']),
      webhookUrl: uriOrNull(map['webhookUrl']),
      redirectionUrl: uriOrNull(map['redirectionUrl']),
    );
  }

  final String? customParameter;
  final String referenceId;
  final String id;
  final String? code;
  final String? total;
  final String? currency;
  final String? type;
  final String? paymentMethod;
  final LinkStatus? status;
  final DateTime? completedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Uri? url;
  final Uri? webhookUrl;
  final Uri? redirectionUrl;
}

class ListLinksQuery {
  const ListLinksQuery({
    this.skip,
    this.take,
    this.statuses = const <LinkStatus>{},
  });

  final int? skip;
  final int? take;
  final Set<LinkStatus> statuses;

  Map<String, dynamic> toQueryParameters() {
    return <String, dynamic>{
      if (skip != null) 'skip': skip,
      if (take != null) 'take': take,
      if (statuses.isNotEmpty)
        'statuses': statuses
            .map((status) => status.value)
            .toList(growable: false),
    };
  }
}

class BatchLinksRequest {
  const BatchLinksRequest(this.referenceIds);

  final List<String> referenceIds;

  JsonMap toJson() {
    return <String, dynamic>{'referenceIds': referenceIds};
  }
}

class BatchLinksResult {
  const BatchLinksResult({
    required this.data,
    required this.message,
    required this.totalRequested,
    required this.totalFound,
  });

  factory BatchLinksResult.fromJson(JsonMap json) {
    return BatchLinksResult(
      data: listOf(json['data'], PaymentLink.fromJson),
      message: json['message']?.toString() ?? '',
      totalRequested: intOrNull(json['totalRequested']) ?? 0,
      totalFound: intOrNull(json['totalFound']) ?? 0,
    );
  }

  final List<PaymentLink> data;
  final String message;
  final int totalRequested;
  final int totalFound;
}
