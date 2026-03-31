import '../core/json_utils.dart';

/// Environment used when creating a payment link.
enum LinkEnvironment {
  /// Creates a live payment link.
  live('live'),

  /// Creates a test payment link.
  test('test');

  /// Creates a link environment value.
  const LinkEnvironment(this.value);

  /// Raw API value.
  final String value;
}

/// Adjustment type for a line item attached to a payment link.
enum LinkLineItemType {
  /// Adds the amount to the total.
  increase('increase'),

  /// Subtracts the amount from the total.
  decrease('decrease');

  /// Creates a line item type value.
  const LinkLineItemType(this.value);

  /// Raw API value.
  final String value;
}

/// Current status of a payment link.
enum LinkStatus {
  /// The link has been created.
  created('Created'),

  /// The link is awaiting payment.
  pending('Pending'),

  /// The payment is being processed.
  processing('Processing'),

  /// The payment has completed.
  complete('Complete'),

  /// The order was delivered.
  delivered('Delivered'),

  /// The link was cancelled.
  cancelled('Cancelled'),

  /// The payment was rejected.
  rejected('Rejected'),

  /// The order was returned.
  returned('Returned');

  /// Creates a link status value.
  const LinkStatus(this.value);

  /// Raw API value.
  final String value;

  /// Parses a status from an API value.
  static LinkStatus? fromValue(String? value) {
    for (final status in values) {
      if (status.value.toLowerCase() == value?.toLowerCase()) {
        return status;
      }
    }

    return null;
  }
}

/// One line item included in a payment link request.
class LinkLineItem {
  /// Creates a link line item.
  const LinkLineItem({
    required this.label,
    required this.amount,
    required this.type,
  });

  /// Parses a line item from JSON.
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

  /// Human-readable line item label.
  final String label;

  /// Amount of the line item.
  final double amount;

  /// Whether the line item increases or decreases the total.
  final LinkLineItemType type;

  /// Converts this line item to JSON.
  JsonMap toJson() {
    return <String, dynamic>{
      'label': label,
      'amount': amount,
      'type': type.value,
    };
  }
}

/// Request body used to create a Wayl payment link.
class CreateLinkRequest {
  /// Creates a payment link request.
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

  /// Link environment to create.
  final LinkEnvironment env;

  /// Merchant-defined unique reference for the payment.
  final String referenceId;

  /// Total amount for the payment link.
  final double total;

  /// Currency code sent to the API.
  final String currency;

  /// Optional merchant-specific value echoed back by the API.
  final String? customParameter;

  /// Line items applied to the payment total.
  final List<LinkLineItem> lineItems;

  /// Webhook URL used for payment status callbacks.
  final Uri? webhookUrl;

  /// Shared secret used to verify webhook signatures.
  final String? webhookSecret;

  /// URL the customer is redirected to after payment.
  final Uri? redirectionUrl;

  /// Converts this request to JSON.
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

/// Payment link returned by the Wayl API.
class PaymentLink {
  /// Creates a payment link model.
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

  /// Parses a payment link from JSON.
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

  /// Optional merchant-defined custom parameter.
  final String? customParameter;

  /// Merchant-defined unique payment reference.
  final String referenceId;

  /// Unique link identifier.
  final String id;

  /// Short code associated with the link.
  final String? code;

  /// Total amount returned by the API.
  final String? total;

  /// Currency code.
  final String? currency;

  /// Link type returned by the API.
  final String? type;

  /// Payment method used by the customer, when available.
  final String? paymentMethod;

  /// Current status of the payment link.
  final LinkStatus? status;

  /// Completion time, if the payment finished.
  final DateTime? completedAt;

  /// Creation timestamp.
  final DateTime? createdAt;

  /// Last update timestamp.
  final DateTime? updatedAt;

  /// Checkout URL for this payment link.
  final Uri? url;

  /// Configured webhook URL.
  final Uri? webhookUrl;

  /// Configured redirection URL.
  final Uri? redirectionUrl;
}

/// Query parameters used when listing payment links.
class ListLinksQuery {
  /// Creates a list-links query.
  const ListLinksQuery({
    this.skip,
    this.take,
    this.statuses = const <LinkStatus>{},
  });

  /// Number of records to skip.
  final int? skip;

  /// Maximum number of records to return.
  final int? take;

  /// Optional set of statuses to filter by.
  final Set<LinkStatus> statuses;

  /// Converts the query to URL query parameters.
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

/// Request body used to fetch multiple links by reference ID.
class BatchLinksRequest {
  /// Creates a batch link lookup request.
  const BatchLinksRequest(this.referenceIds);

  /// Merchant reference IDs to look up.
  final List<String> referenceIds;

  /// Converts the request to JSON.
  JsonMap toJson() {
    return <String, dynamic>{'referenceIds': referenceIds};
  }
}

/// Result returned by the batch link lookup endpoint.
class BatchLinksResult {
  /// Creates a batch lookup result.
  const BatchLinksResult({
    required this.data,
    required this.message,
    required this.totalRequested,
    required this.totalFound,
  });

  /// Parses a batch lookup result from JSON.
  factory BatchLinksResult.fromJson(JsonMap json) {
    return BatchLinksResult(
      data: listOf(json['data'], PaymentLink.fromJson),
      message: json['message']?.toString() ?? '',
      totalRequested: intOrNull(json['totalRequested']) ?? 0,
      totalFound: intOrNull(json['totalFound']) ?? 0,
    );
  }

  /// Matching payment links.
  final List<PaymentLink> data;

  /// API message.
  final String message;

  /// Number of reference IDs requested.
  final int totalRequested;

  /// Number of links found by the API.
  final int totalFound;
}
