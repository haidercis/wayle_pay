# wayl_pay

`wayl_pay` is a typed Dart client for the Wayl merchant API.

It wraps the public `v1` merchant endpoints exposed at `https://api.thewayl.com` and handles:

- API key authentication through `X-WAYL-AUTHENTICATION`
- Environment switching between production and staging
- Payment link creation in both `live` and `test` modes
- Typed request and response models
- Pagination and status filters
- Consistent API error handling with validation details
- A raw JSON request escape hatch for forward compatibility

## Covered routes

The package currently covers all public merchant routes documented in the Wayl OpenAPI document:

- `GET /api/v1/verify-auth-key`
- `GET /api/v1/channels`
- `POST /api/v1/links`
- `GET /api/v1/links`
- `GET /api/v1/links/{referenceId}`
- `POST /api/v1/links/{referenceId}/invalidate`
- `POST /api/v1/links/{referenceId}/invalidate-if-pending`
- `POST /api/v1/links/batch`
- `GET /api/v1/products`
- `GET /api/v1/products/{productId}`
- `GET /api/v1/subscriptions`
- `GET /api/v1/subscriptions/{productId}`
- `GET /api/v1/subscribers`
- `POST /api/v1/refunds`
- `GET /api/v1/refunds`
- `GET /api/v1/refunds/{refundId}`
- `DELETE /api/v1/refunds/{refundId}/cancel`

## Installation

Add the package to your Dart or Flutter application:

```yaml
dependencies:
	wayl_pay: ^0.2.5
```



## Webhook Verification

Wayl sends payment status updates to your webhook URL. To verify the authenticity of these webhooks:

1. Set a `webhookSecret` when creating a payment link.
2. When your server receives a webhook, use the `WaylWebhookVerifier` utility:

```dart
import 'package:wayl_pay/wayl_pay.dart';

final isValid = WaylWebhookVerifier.verify(
	payload: requestBody, // raw POST body
	signature: request.headers['x-wayl-signature'],
	secret: 'your-webhook-secret',
);

if (!isValid) {
	// Reject the webhook
}
```

This uses HMAC-SHA256 to verify the signature. Always check the signature before processing the webhook payload.

---

## How it works

**wayl_pay** provides a strongly-typed, modern Dart interface for the Wayl merchant API. It is designed for both Dart and Flutter projects, and abstracts away raw HTTP, authentication, and error handling.

### Architecture

- **WaylPayClient**: The main entry point. Configure with your API key and environment (production or staging).
- **API Groups**: Access endpoints via logical groups: `client.links`, `client.products`, `client.subscriptions`, `client.refunds`, etc.
- **Typed Models**: All requests and responses use Dart classes, so you get autocompletion and type safety.
- **Error Handling**: All errors throw `WaylApiException`, which includes HTTP status, message, and validation errors (if any).
- **Extensibility**: For new or undocumented endpoints, use `client.requestJson` to send custom requests and receive raw JSON.

### Request Flow

1. Instantiate `WaylPayClient` with your API key:
	 ```dart
	 final client = WaylPayClient(apiKey: 'YOUR_KEY');
	 ```
2. Call an endpoint (e.g., create a payment link):
	 ```dart
	 final response = await client.links.create(CreateLinkRequest(...));
	 print(response.data.url);
	 ```
3. Handle errors with try/catch:
	 ```dart
	 try {
		 await client.refunds.create(...);
	 } on WaylApiException catch (e) {
		 print(e.message);
	 }
	 ```
4. Close the client when done:
	 ```dart
	 client.close();
	 ```

### Features

- **Authentication**: Uses the `X-WAYL-AUTHENTICATION` header automatically.
- **Environment Switching**: Use `WaylEnvironment.production` or `WaylEnvironment.staging`.
- **Pagination & Filtering**: Query objects like `ListLinksQuery` and `ListProductsQuery` make pagination and filtering easy.
- **Validation Errors**: If the API returns validation errors, they are available in `WaylApiException.errors`.
- **Testability**: All HTTP is injectable for mocking in tests.

### Example: List Pending Links

```dart
final links = await client.links.list(
	const ListLinksQuery(statuses: {LinkStatus.pending}),
);
for (final link in links.data) {
	print(link.referenceId);
}
```

---

## Quick start

```dart
import 'package:wayl_pay/wayl_pay.dart';

Future<void> main() async {
	final client = WaylPayClient(
		apiKey: 'YOUR_WAYL_API_KEY',
		environment: WaylEnvironment.production,
	);

	final auth = await client.authentication.verifyKey();
	print(auth.message);

	final links = await client.links.list(
		const ListLinksQuery(take: 20, statuses: {LinkStatus.pending}),
	);

	for (final link in links.data) {
		print('${link.referenceId}: ${link.status?.value ?? 'unknown'}');
	}

	client.close();
}
```

## Creating a payment link

```dart
final response = await client.links.create(
	CreateLinkRequest(
		env: LinkEnvironment.live,
		referenceId: 'invoice-2026-0001',
		total: 25000,
		customParameter: 'customer-42',
		lineItems: const [
			LinkLineItem(
				label: 'Premium Plan',
				amount: 25000,
				type: LinkLineItemType.increase,
			),
		],
		webhookUrl: Uri.parse('https://example.com/webhooks/wayl'),
		webhookSecret: 'replace-with-a-long-secret',
		redirectionUrl: Uri.parse('https://example.com/payment-complete'),
	),
);

print(response.data.url);
```

## Creating a test payment link

Use `LinkEnvironment.test` when you want Wayl to create a test payment link instead of a live one:

```dart
final response = await client.links.create(
	CreateLinkRequest(
		env: LinkEnvironment.test,
		referenceId: 'invoice-test-0001',
		total: 25000,
		webhookUrl: Uri.parse('https://example.com/webhooks/wayl'),
		webhookSecret: 'replace-with-a-long-secret',
		redirectionUrl: Uri.parse('https://example.com/payment-complete'),
		lineItems: const [
			LinkLineItem(
				label: 'Test payment',
				amount: 25000,
				type: LinkLineItemType.increase,
			),
		],
	),
);

print(response.data.url);
```

This sends `env: "test"` to the Wayl API, which is useful for integration testing before switching to `LinkEnvironment.live`.
Wayl also requires `webhookUrl`, `webhookSecret`, and `redirectionUrl` when creating a link.

## Working with subscriptions

Wayl exposes subscriptions through two separate concepts:

- `client.subscriptions`: subscription products or plans that exist in your merchant account
- `client.subscribers`: customers who are currently attached to those subscription products

This package currently supports the public subscription endpoints documented by Wayl:

- list subscription products
- fetch one subscription product by its product ID
- list subscribers, optionally filtered by status

The current public merchant API surface used by this package does not expose subscription creation, pause, resume, or cancellation endpoints. In practice, that means `wayl_pay` can currently read subscription data, but not mutate subscription state unless Wayl documents additional endpoints later.

### List subscription products

```dart
final products = await client.subscriptions.list(
	const ListSubscriptionsQuery(take: 10),
);

for (final product in products.data) {
	print('${product.id}: ${product.title}');
	print('Period: ${product.subscriptionPeriod?.value ?? 'unknown'}');
	print('Amount: ${product.amount ?? 'unknown'} ${product.currency ?? ''}');
}
```

### Get one subscription product

```dart
final product = await client.subscriptions.getById('subscription_product_id');
print(product.data.title);
```

### List subscribers

```dart
final subscribers = await client.subscribers.list(
	const ListSubscribersQuery(
		take: 10,
		status: SubscriberStatus.active,
	),
);

for (final subscriber in subscribers.data) {
	print(subscriber.id);
	print(subscriber.customer.name);
	print(subscriber.status?.value);
	print(subscriber.nextBillingAt);
}
```

### How to test subscriptions

1. Make sure your merchant account already has subscription products configured in Wayl.
2. Run the example app with your API key.
3. Check the printed subscription product count.
4. If products exist, the example will fetch the first one by ID.
5. The example will also list up to 5 subscribers from your account.

If your account has no subscription products or subscribers yet, the calls should still succeed, but the returned lists will be empty.

## Error handling

```dart
try {
	await client.refunds.create(
		const CreateRefundRequest(
			referenceId: 'invoice-2026-0001',
			reason: 'A detailed refund explanation with at least one hundred characters so it satisfies the API validation requirements.',
			amount: 1000,
		),
	);
} on WaylApiException catch (error) {
	print(error.message);
	for (final validationError in error.errors) {
		print('${validationError.path.join('.')}: ${validationError.message}');
	}
}
```

## Notes

- All amounts are in IQD.
- The API uses your merchant key in the `X-WAYL-AUTHENTICATION` header.
- Use `WaylEnvironment.staging` for test integrations if you have staging credentials.
- Use `LinkEnvironment.test` when creating links for payment-flow testing.
- `WaylPayClient.requestJson` is available for new endpoints that may be added before this package is updated.

