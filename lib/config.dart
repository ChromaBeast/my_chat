/// Application configuration using compile-time constants.
///
/// Pass values via `--dart-define` when running:
/// ```
/// flutter run --dart-define=CLOUDFLARE_ACCOUNT_ID=xxx --dart-define=CLOUDFLARE_API_TOKEN=xxx
/// ```
class Config {
  Config._();

  static const String cloudflareAccountId = String.fromEnvironment(
    'CLOUDFLARE_ACCOUNT_ID',
  );

  static const String cloudflareApiToken = String.fromEnvironment(
    'CLOUDFLARE_API_TOKEN',
  );
}
