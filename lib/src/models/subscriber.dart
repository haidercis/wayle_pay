import '../core/json_utils.dart';
import 'common.dart';
import 'subscription.dart';

enum SubscriberStatus {
  active('Active'),
  retrying('Retrying'),
  paused('Paused'),
  cancelled('Cancelled'),
  pendingCancellation('PendingCancellation');

  const SubscriberStatus(this.value);

  final String value;

  static SubscriberStatus? fromValue(String? value) {
    for (final status in values) {
      if (status.value.toLowerCase() == value?.toLowerCase()) {
        return status;
      }
    }

    return null;
  }
}

class SubscriberProductSnapshot {
  const SubscriberProductSnapshot({
    required this.id,
    required this.title,
    this.price,
    this.subscriptionPeriod,
    this.gracePeriod,
    this.pausedSubscription,
  });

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

  final String id;
  final String title;
  final double? price;
  final SubscriptionPeriod? subscriptionPeriod;
  final double? gracePeriod;
  final bool? pausedSubscription;
}

class SubscriberCustomer {
  const SubscriberCustomer({
    required this.id,
    this.name,
    this.email,
    this.phone,
    this.address,
  });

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

  final String id;
  final String? name;
  final String? email;
  final String? phone;
  final String? address;
}

class Subscriber {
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

  final String id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final double? amount;
  final String? currency;
  final SubscriptionPeriod? period;
  final SubscriberStatus? status;
  final DateTime? nextBillingAt;
  final double? pendingAmount;
  final DateTime? unpaidSince;
  final int? retryCount;
  final DateTime? cancelledAt;
  final String? cancelledBy;
  final String? cancelledReason;
  final SubscriberProductSnapshot product;
  final SubscriberCustomer customer;
}

class ListSubscribersQuery extends PaginationQuery {
  const ListSubscribersQuery({super.skip, super.take, this.status});

  final SubscriberStatus? status;

  @override
  Map<String, dynamic> toQueryParameters() {
    return <String, dynamic>{
      ...super.toQueryParameters(),
      if (status != null) 'status': status!.value,
    };
  }
}
