import '../core/json_utils.dart';
import 'common.dart';

/// Billing period for a subscription product.
enum SubscriptionPeriod {
  /// Daily billing.
  daily('Daily'),

  /// Weekly billing.
  weekly('Weekly'),

  /// Monthly billing.
  monthly('Monthly'),

  /// Yearly billing.
  yearly('Yearly');

  /// Creates a subscription period value.
  const SubscriptionPeriod(this.value);

  /// Raw API value.
  final String value;

  /// Parses a period from an API value.
  static SubscriptionPeriod? fromValue(String? value) {
    for (final period in values) {
      if (period.value.toLowerCase() == value?.toLowerCase()) {
        return period;
      }
    }

    return null;
  }
}

/// Subscription product or plan returned by Wayl.
class SubscriptionProduct {
  /// Creates a subscription product model.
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

  /// Parses a subscription product from JSON.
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

  /// Unique product identifier.
  final String id;

  /// Display title for the subscription product.
  final String title;

  /// Creation timestamp.
  final DateTime? createdAt;

  /// Last update timestamp.
  final DateTime? updatedAt;

  /// Amount returned by the API.
  final String? amount;

  /// Currency code.
  final String? currency;

  /// Billing period.
  final SubscriptionPeriod? subscriptionPeriod;

  /// Grace period value, when configured.
  final double? gracePeriod;

  /// Whether new billing is paused for this product.
  final bool? pausedSubscription;
}

/// Query parameters used when listing subscription products.
class ListSubscriptionsQuery extends PaginationQuery {
  /// Creates a list-subscriptions query.
  const ListSubscriptionsQuery({super.skip, super.take});
}
