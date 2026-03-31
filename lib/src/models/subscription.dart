import '../core/json_utils.dart';
import 'common.dart';

enum SubscriptionPeriod {
  daily('Daily'),
  weekly('Weekly'),
  monthly('Monthly'),
  yearly('Yearly');

  const SubscriptionPeriod(this.value);

  final String value;

  static SubscriptionPeriod? fromValue(String? value) {
    for (final period in values) {
      if (period.value.toLowerCase() == value?.toLowerCase()) {
        return period;
      }
    }

    return null;
  }
}

class SubscriptionProduct {
  const SubscriptionProduct({
    required this.id,
    required this.title,
    this.createdAt,
    this.updatedAt,
    this.amount,
    this.currency,
    this.subscriptionPeriod,
    this.gracePeriod,
    this.pausedSubscription,
  });

  factory SubscriptionProduct.fromJson(Object? json) {
    final map = mapOrEmpty(json);

    return SubscriptionProduct(
      createdAt: dateTimeOrNull(map['createdAt']),
      updatedAt: dateTimeOrNull(map['updatedAt']),
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      amount: stringOrNull(map['amount']),
      currency: stringOrNull(map['currency']),
      subscriptionPeriod: SubscriptionPeriod.fromValue(
        stringOrNull(map['subscriptionPeriod']),
      ),
      gracePeriod: doubleOrNull(map['gracePeriod']),
      pausedSubscription: boolOrNull(map['pausedSubscription']),
    );
  }

  final String id;
  final String title;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? amount;
  final String? currency;
  final SubscriptionPeriod? subscriptionPeriod;
  final double? gracePeriod;
  final bool? pausedSubscription;
}

class ListSubscriptionsQuery extends PaginationQuery {
  const ListSubscriptionsQuery({super.skip, super.take});
}
