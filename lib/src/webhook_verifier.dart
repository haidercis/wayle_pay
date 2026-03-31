import 'dart:convert';
import 'package:crypto/crypto.dart';

/// Utility for verifying Wayl webhook signatures using HMAC-SHA256.
///
/// Usage:
///   final isValid = WaylWebhookVerifier.verify(
///     payload: requestBody,
///     signature: request.headers['x-wayl-signature'],
///     secret: webhookSecret,
///   );
class WaylWebhookVerifier {
  /// Verifies the webhook signature using HMAC-SHA256.
  ///
  /// [payload] is the raw request body (as bytes or string).
  /// [signature] is the value from the 'x-wayl-signature' header.
  /// [secret] is your webhook secret.
  static bool verify({
    required Object payload,
    required String? signature,
    required String secret,
  }) {
    if (signature == null || signature.isEmpty) return false;
    final key = utf8.encode(secret);
    final bytes = payload is List<int>
        ? payload
        : utf8.encode(payload.toString());
    final hmac = Hmac(sha256, key);
    final digest = hmac.convert(bytes);
    final expected = digest.toString();
    return _constantTimeEqual(signature, expected);
  }

  /// Constant-time string comparison to prevent timing attacks.
  static bool _constantTimeEqual(String a, String b) {
    if (a.length != b.length) return false;
    var result = 0;
    for (var i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return result == 0;
  }
}
