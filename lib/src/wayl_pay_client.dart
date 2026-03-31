import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'core/environment.dart';
import 'core/exception.dart';
import 'core/json_utils.dart';
import 'models/channel.dart';
import 'models/common.dart';
import 'models/link.dart';
import 'models/product.dart';
import 'models/refund.dart';
import 'models/subscriber.dart';
import 'models/subscription.dart';

/// Main entry point for calling the Wayl merchant API.
class WaylPayClient {
  /// Creates a Wayl API client.
  ///
  /// Provide [apiKey] and optionally override the target [environment], request
  /// [timeout], [baseUrl], or injected [httpClient].
  WaylPayClient({
    required this.apiKey,
    this.environment = WaylEnvironment.production,
    this.timeout = const Duration(seconds: 30),
    String? baseUrl,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client(),
       _ownsHttpClient = httpClient == null,
       baseUrl = _normalizeBaseUrl(baseUrl ?? environment.baseUrl);

  /// Merchant API key sent in the `X-WAYL-AUTHENTICATION` header.
  final String apiKey;

  /// API environment used to determine the base URL.
  final WaylEnvironment environment;

  /// Per-request timeout used for all calls.
  final Duration timeout;

  /// Normalized base URL used for requests.
  final String baseUrl;

  final http.Client _httpClient;
  final bool _ownsHttpClient;

  /// Access authentication endpoints.
  AuthenticationApi get authentication => AuthenticationApi._(this);

  /// Access payment channel endpoints.
  ChannelsApi get channels => ChannelsApi._(this);

  /// Access payment link endpoints.
  LinksApi get links => LinksApi._(this);

  /// Access product endpoints.
  ProductsApi get products => ProductsApi._(this);

  /// Access subscription product endpoints.
  SubscriptionsApi get subscriptions => SubscriptionsApi._(this);

  /// Access subscriber endpoints.
  SubscribersApi get subscribers => SubscribersApi._(this);

  /// Access refund endpoints.
  RefundsApi get refunds => RefundsApi._(this);

  /// Sends a raw JSON request to Wayl and returns the decoded JSON object.
  Future<JsonMap> requestJson({
    required String method,
    required String path,
    Map<String, dynamic>? queryParameters,
    Object? body,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final request = http.Request(method.toUpperCase(), uri)
      ..headers.addAll(<String, String>{
        'Accept': 'application/json',
        'X-WAYL-AUTHENTICATION': apiKey,
      });

    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    http.StreamedResponse streamedResponse;

    try {
      streamedResponse = await _httpClient.send(request).timeout(timeout);
    } on TimeoutException {
      throw const WaylApiException(message: 'The request to Wayl timed out.');
    } on http.ClientException catch (error) {
      throw WaylApiException(message: error.message);
    }

    final response = await http.Response.fromStream(streamedResponse);
    final bodyText = utf8.decode(response.bodyBytes);
    final decoded = bodyText.isEmpty
        ? <String, dynamic>{}
        : _decodeJson(bodyText);

    if (response.statusCode >= 400) {
      throw _toApiException(response.statusCode, bodyText, decoded);
    }

    return decoded;
  }

  /// Closes the internally owned HTTP client.
  void close() {
    if (_ownsHttpClient) {
      _httpClient.close();
    }
  }

  Uri _buildUri(String path, Map<String, dynamic>? queryParameters) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$baseUrl$normalizedPath');
    final normalizedQueryParameters = _normalizeQueryParameters(
      queryParameters,
    );

    if (normalizedQueryParameters == null) {
      return uri;
    }

    return uri.replace(
      query: _encodeQueryParameters(normalizedQueryParameters),
    );
  }

  JsonMap _decodeJson(String bodyText) {
    final decoded = jsonDecode(bodyText);
    if (decoded is JsonMap) {
      return decoded;
    }

    if (decoded is Map) {
      return decoded.map((key, value) => MapEntry(key.toString(), value));
    }

    throw WaylApiException(
      message: 'Wayl returned a non-object JSON payload.',
      responseBody: bodyText,
    );
  }

  WaylApiException _toApiException(
    int statusCode,
    String bodyText,
    JsonMap decoded,
  ) {
    final errors = listOf(
      decoded['errors'],
      (item) => WaylValidationError.fromJson(mapOrEmpty(item)),
    );

    return WaylApiException(
      message: decoded['message']?.toString() ?? 'Wayl request failed.',
      statusCode: statusCode,
      errors: errors,
      responseBody: bodyText,
    );
  }

  static String _normalizeBaseUrl(String baseUrl) {
    return baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
  }

  static Map<String, List<String>>? _normalizeQueryParameters(
    Map<String, dynamic>? queryParameters,
  ) {
    if (queryParameters == null || queryParameters.isEmpty) {
      return null;
    }

    final result = <String, List<String>>{};

    for (final entry in queryParameters.entries) {
      final value = entry.value;
      if (value == null) {
        continue;
      }

      if (value is Iterable) {
        final values = value
            .where((item) => item != null)
            .map((item) => item.toString())
            .toList(growable: false);

        if (values.isNotEmpty) {
          result[entry.key] = values;
        }

        continue;
      }

      result[entry.key] = <String>[value.toString()];
    }

    return result.isEmpty ? null : result;
  }

  static String _encodeQueryParameters(Map<String, List<String>> parameters) {
    final pairs = <String>[];

    for (final entry in parameters.entries) {
      final encodedKey = Uri.encodeQueryComponent(entry.key);

      for (final value in entry.value) {
        pairs.add('$encodedKey=${Uri.encodeQueryComponent(value)}');
      }
    }

    return pairs.join('&');
  }
}

/// API group for authentication-related endpoints.
class AuthenticationApi {
  const AuthenticationApi._(this._client);

  final WaylPayClient _client;

  /// Verifies that the configured API key is valid.
  Future<WaylResponse<JsonMap>> verifyKey() async {
    final json = await _client.requestJson(
      method: 'GET',
      path: '/api/v1/verify-auth-key',
    );

    return WaylResponse<JsonMap>.fromJson(json, mapOrEmpty);
  }
}

/// API group for payment channel endpoints.
class ChannelsApi {
  const ChannelsApi._(this._client);

  final WaylPayClient _client;

  /// Lists payment channels enabled for the merchant.
  Future<WaylResponse<List<PaymentChannel>>> list() async {
    final json = await _client.requestJson(
      method: 'GET',
      path: '/api/v1/channels',
    );
    return WaylResponse<List<PaymentChannel>>.fromJson(
      json,
      (value) => listOf(value, PaymentChannel.fromJson),
    );
  }
}

/// API group for payment link endpoints.
class LinksApi {
  const LinksApi._(this._client);

  final WaylPayClient _client;

  /// Creates a new payment link.
  Future<WaylResponse<PaymentLink>> create(CreateLinkRequest request) async {
    final json = await _client.requestJson(
      method: 'POST',
      path: '/api/v1/links',
      body: request.toJson(),
    );

    return WaylResponse<PaymentLink>.fromJson(json, PaymentLink.fromJson);
  }

  /// Lists payment links using an optional filter query.
  Future<WaylResponse<List<PaymentLink>>> list([
    ListLinksQuery query = const ListLinksQuery(),
  ]) async {
    final json = await _client.requestJson(
      method: 'GET',
      path: '/api/v1/links',
      queryParameters: query.toQueryParameters(),
    );

    return WaylResponse<List<PaymentLink>>.fromJson(
      json,
      (value) => listOf(value, PaymentLink.fromJson),
    );
  }

  /// Fetches one payment link by merchant reference ID.
  Future<WaylResponse<PaymentLink>> getByReferenceId(String referenceId) async {
    final json = await _client.requestJson(
      method: 'GET',
      path: '/api/v1/links/$referenceId',
    );

    return WaylResponse<PaymentLink>.fromJson(json, PaymentLink.fromJson);
  }

  /// Invalidates a payment link.
  Future<WaylResponse<PaymentLink>> invalidate(String referenceId) async {
    final json = await _client.requestJson(
      method: 'POST',
      path: '/api/v1/links/$referenceId/invalidate',
    );

    return WaylResponse<PaymentLink>.fromJson(json, PaymentLink.fromJson);
  }

  /// Invalidates a payment link only when it is still pending.
  Future<WaylResponse<PaymentLink>> invalidateIfPending(
    String referenceId,
  ) async {
    final json = await _client.requestJson(
      method: 'POST',
      path: '/api/v1/links/$referenceId/invalidate-if-pending',
    );

    return WaylResponse<PaymentLink>.fromJson(json, PaymentLink.fromJson);
  }

  /// Fetches multiple payment links by their reference IDs.
  Future<BatchLinksResult> batchGet(BatchLinksRequest request) async {
    final json = await _client.requestJson(
      method: 'POST',
      path: '/api/v1/links/batch',
      body: request.toJson(),
    );

    return BatchLinksResult.fromJson(json);
  }
}

/// API group for product endpoints.
class ProductsApi {
  const ProductsApi._(this._client);

  final WaylPayClient _client;

  /// Lists products using an optional filter query.
  Future<WaylResponse<List<Product>>> list([
    ListProductsQuery query = const ListProductsQuery(),
  ]) async {
    final json = await _client.requestJson(
      method: 'GET',
      path: '/api/v1/products',
      queryParameters: query.toQueryParameters(),
    );

    return WaylResponse<List<Product>>.fromJson(
      json,
      (value) => listOf(value, Product.fromJson),
    );
  }

  /// Fetches one product by ID.
  Future<WaylResponse<Product>> getById(String productId) async {
    final json = await _client.requestJson(
      method: 'GET',
      path: '/api/v1/products/$productId',
    );

    return WaylResponse<Product>.fromJson(json, Product.fromJson);
  }
}

/// API group for subscription product endpoints.
class SubscriptionsApi {
  const SubscriptionsApi._(this._client);

  final WaylPayClient _client;

  /// Lists subscription products using an optional filter query.
  Future<WaylResponse<List<SubscriptionProduct>>> list([
    ListSubscriptionsQuery query = const ListSubscriptionsQuery(),
  ]) async {
    final json = await _client.requestJson(
      method: 'GET',
      path: '/api/v1/subscriptions',
      queryParameters: query.toQueryParameters(),
    );

    return WaylResponse<List<SubscriptionProduct>>.fromJson(
      json,
      (value) => listOf(value, SubscriptionProduct.fromJson),
    );
  }

  /// Fetches one subscription product by ID.
  Future<WaylResponse<SubscriptionProduct>> getById(String productId) async {
    final json = await _client.requestJson(
      method: 'GET',
      path: '/api/v1/subscriptions/$productId',
    );

    return WaylResponse<SubscriptionProduct>.fromJson(
      json,
      SubscriptionProduct.fromJson,
    );
  }
}

/// API group for subscriber endpoints.
class SubscribersApi {
  const SubscribersApi._(this._client);

  final WaylPayClient _client;

  /// Lists subscribers using an optional filter query.
  Future<WaylResponse<List<Subscriber>>> list([
    ListSubscribersQuery query = const ListSubscribersQuery(),
  ]) async {
    final json = await _client.requestJson(
      method: 'GET',
      path: '/api/v1/subscribers',
      queryParameters: query.toQueryParameters(),
    );

    return WaylResponse<List<Subscriber>>.fromJson(
      json,
      (value) => listOf(value, Subscriber.fromJson),
    );
  }
}

/// API group for refund endpoints.
class RefundsApi {
  const RefundsApi._(this._client);

  final WaylPayClient _client;

  /// Creates a refund request.
  Future<WaylResponse<Refund>> create(CreateRefundRequest request) async {
    final json = await _client.requestJson(
      method: 'POST',
      path: '/api/v1/refunds',
      body: request.toJson(),
    );

    return WaylResponse<Refund>.fromJson(json, Refund.fromJson);
  }

  /// Lists refunds using an optional filter query.
  Future<WaylResponse<List<Refund>>> list([
    ListRefundsQuery query = const ListRefundsQuery(),
  ]) async {
    final json = await _client.requestJson(
      method: 'GET',
      path: '/api/v1/refunds',
      queryParameters: query.toQueryParameters(),
    );

    return WaylResponse<List<Refund>>.fromJson(
      json,
      (value) => listOf(value, Refund.fromJson),
    );
  }

  /// Fetches one refund by ID.
  Future<WaylResponse<Refund>> getById(String refundId) async {
    final json = await _client.requestJson(
      method: 'GET',
      path: '/api/v1/refunds/$refundId',
    );

    return WaylResponse<Refund>.fromJson(json, Refund.fromJson);
  }

  /// Cancels a pending refund by ID.
  Future<WaylResponse<Refund>> cancel(String refundId) async {
    final json = await _client.requestJson(
      method: 'DELETE',
      path: '/api/v1/refunds/$refundId/cancel',
    );

    return WaylResponse<Refund>.fromJson(json, Refund.fromJson);
  }
}
