import '../core/json_utils.dart';

class PaymentChannel {
  const PaymentChannel({required this.id, required this.name, this.icon});

  factory PaymentChannel.fromJson(Object? json) {
    final map = mapOrEmpty(json);

    return PaymentChannel(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      icon: uriOrNull(map['icon']),
    );
  }

  final String id;
  final String name;
  final Uri? icon;
}
