## 0.2.5

- Extended the example app to demonstrate subscription product and subscriber reads.
- Added a dedicated README section explaining subscription support and current API limits.

## 0.2.4

- Updated the example app to read credentials from environment variables.
- Fixed the test payment example to include required webhook and redirection fields.
- Aligned README examples with the current Wayl API requirements.

## 0.2.3

- Documented test payment link support in the README.
- Updated installation instructions for the latest published version.

## 0.2.2

- Version bump for maintenance release. Updated README and dependency instructions.

## 0.2.1

- Updated changelog to include 0.2.0 release notes and fixed pub.dev validation warning.

# Changelog

## 0.2.0

- Added webhook signature verification utility (`WaylWebhookVerifier`) for secure webhook handling.
- Improved documentation and usage examples in README.
- Ensured `crypto` is a direct dependency for webhook verification.
- General polish and premium feature groundwork for payment status polling, retry helpers, and extensibility.

## 0.1.0

- Initial public release.
- Added typed support for all public Wayl merchant v1 endpoints.
- Added typed request and response models for links, products, subscriptions, subscribers, refunds, and channels.
- Added structured API error handling and tests for request wiring and parsing.