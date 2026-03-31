import '../core/json_utils.dart';

/// One payment channel enabled for the merchant.
class PaymentChannel {
  /// Creates a payment channel model.
  const PaymentChannel({required this.id, required this.name, this.icon});

  /// Parses a payment channel from JSON.
  factory PaymentChannel.fromJson(Object? json) {
    final map = mapOrEmpty(json);

    return PaymentChannel(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      icon: uriOrNull(map['icon']),
    );
  }

  /// Unique channel identifier.
  final String id;

  /// Display name of the payment channel.
  final String name;

  /// Optional channel icon URL.
  final Uri? icon;
}
