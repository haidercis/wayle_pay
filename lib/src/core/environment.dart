enum WaylEnvironment {
  production('https://api.thewayl.com'),
  staging('https://api.thewayl-staging.com');

  const WaylEnvironment(this.baseUrl);

  final String baseUrl;
}
