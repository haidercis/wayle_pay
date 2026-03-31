/// API environment used by [WaylPayClient] to choose the Wayl base URL.
enum WaylEnvironment {
  /// Production Wayl API.
  production('https://api.thewayl.com'),

  /// Staging Wayl API.
  staging('https://api.thewayl-staging.com');

  /// Creates a Wayl API environment value.
  const WaylEnvironment(this.baseUrl);

  /// Base URL used for requests sent through the client.
  final String baseUrl;
}
