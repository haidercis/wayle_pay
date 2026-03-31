import '../core/json_utils.dart';
import 'common.dart';
import 'subscription.dart';

/// Status of a subscriber record.
enum SubscriberStatus {
  /// Subscriber is active.
  active('Active'),

  /// Billing is retrying after a failed charge.
  retrying('Retrying'),

  /// Subscription is paused.
  paused('Paused'),

  /// Subscription has been cancelled.
  cancelled('Cancelled'),

  /// Cancellation is scheduled but not yet effective.
  pendingCancellation('PendingCancellation');

  /// Creates a subscriber status value.
  const SubscriberStatus(this.value);

  /// Raw API value.
  final String value;

  /// Parses a subscriber status from an API value.
  static SubscriberStatus? fromValue(String? value) {
    for (final status in values) {
      if (status.value.toLowerCase() == value?.toLowerCase()) {
        return status;
      }
    }

    return null;
  }
}

/// Snapshot of the subscription product attached to a subscriber.
class SubscriberProductSnapshot {
  /// Creates a subscriber product snapshot.
  const SubscriberProductSnapshot({
    required this.id,
    required this.title,
    this.price,
    this.subscriptionPeriod,
    this.gracePeriod,
    this.pausedSubscription,
  });

  /// Parses a subscriber product snapshot from JSON.
  factory SubscriberProductSnapshot.fromJson(Object? json) {
    final map = mapOrEmpty(json);

    return SubscriberProductSnapshot(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      price: doubleOrNull(map['price']),
      subscriptionPeriod: SubscriptionPeriod.fromValue(
        stringOrNull(map['subscriptionPeriod']),
      ),
      gracePeriod: doubleOrNull(map['gracePeriod']),
      pausedSubscription: boolOrNull(map['pausedSubscription']),
    );
  }

  /// Product identifier.
  final String id;

  /// Product title.
  final String title;

  /// Product price.
  final double? price;

  /// Billing period.
  final SubscriptionPeriod? subscriptionPeriod;

  /// Grace period.
  final double? gracePeriod;

  /// Whether the product is paused.
  final bool? pausedSubscription;
}

/// Customer information attached to a subscriber.
class SubscriberCustomer {
  /// Creates subscriber customer details.
  const SubscriberCustomer({
    required this.id,
    this.name,
    this.email,
    this.phone,
    this.address,
  });

  /// Parses subscriber customer details from JSON.
  factory SubscriberCustomer.fromJson(Object? json) {
    final map = mapOrEmpty(json);

    return SubscriberCustomer(
      id: map['id']?.toString() ?? '',
      name: stringOrNull(map['name']),
      email: stringOrNull(map['email']),
      phone: stringOrNull(map['phone']),
      address: stringOrNull(map['address']),
    );
  }

  /// Customer identifier.
  final String id;

  /// Customer name.
  final String? name;

  /// Customer email address.
  final String? email;

  /// Customer phone number.
  final String? phone;

  /// Customer address.
  final String? address;
}

/// Subscriber record returned by the Wayl API.
class Subscriber {
  /// Creates a subscriber model.
  const Subscriber({
    required this.id,
    required this.product,
    required this.customer,
    this.createdAt,
    this.updatedAt,
    this.amount,
    this.currency,
    this.period,
    this.status,
    this.nextBillingAt,
    this.pendingAmount,
    this.unpaidSince,
    this.retryCount,
    this.cancelledAt,
    this.cancelledBy,
    this.cancelledReason,
  });

  /// Parses a subscriber from JSON.
  factory Subscriber.fromJson(Object? json) {
    final map = mapOrEmpty(json);

    return Subscriber(
      id: map['id']?.toString() ?? '',
      createdAt: dateTimeOrNull(map['createdAt']),
      updatedAt: dateTimeOrNull(map['updatedAt']),
      amount: doubleOrNull(map['amount']),
      currency: stringOrNull(map['currency']),
      period: SubscriptionPeriod.fromValue(stringOrNull(map['period'])),
      status: SubscriberStatus.fromValue(stringOrNull(map['status'])),
      nextBillingAt: dateTimeOrNull(map['nextBillingAt']),
      pendingAmount: doubleOrNull(map['pendingAmount']),
      unpaidSince: dateTimeOrNull(map['unpaidSince']),
      retryCount: intOrNull(map['retryCount']),
      cancelledAt: dateTimeOrNull(map['cancelledAt']),
      cancelledBy: stringOrNull(map['cancelledBy']),
      cancelledReason: stringOrNull(map['cancelledReason']),
      product: SubscriberProductSnapshot.fromJson(map['product']),
      customer: SubscriberCustomer.fromJson(map['customer']),
    );
  }

  /// Unique subscriber identifier.
  final String id;

  /// Creation timestamp.
  final DateTime? createdAt;

  /// Last update timestamp.
  final DateTime? updatedAt;

  /// Current billing amount.
  final double? amount;

  /// Currency code.
  final String? currency;

  /// Billing period.
  final SubscriptionPeriod? period;

  /// Subscriber status.
  final SubscriberStatus? status;

  /// Next billing timestamp.
  final DateTime? nextBillingAt;

  /// Amount still pending collection.
  final double? pendingAmount;

  /// Time the subscription became unpaid.
  final DateTime? unpaidSince;

  /// Number of retry attempts.
  final int? retryCount;

  /// Cancellation timestamp.
  final DateTime? cancelledAt;

  /// Actor who cancelled the subscription.
  final String? cancelledBy;

  /// Reason for cancellation.
  final String? cancelledReason;

  /// Snapshot of the subscribed product.
  final SubscriberProductSnapshot product;

  /// Customer attached to the subscription.
  final SubscriberCustomer customer;
}

/// Query parameters used when listing subscribers.
class ListSubscribersQuery extends PaginationQuery {
  /// Creates a list-subscribers query.
  const ListSubscribersQuery({super.skip, super.take, this.status});

  /// Optional subscriber status filter.
  final SubscriberStatus? status;

  @override
  /// Converts the query to URL query parameters.
  Map<String, dynamic> toQueryParameters() {
    return <String, dynamic>{
      ...super.toQueryParameters(),
      if (status != null) 'status': status!.value,
    };
  }
}
