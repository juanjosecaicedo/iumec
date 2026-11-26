/// Server the app talks to. The defaults are production; for local testing use
/// `--dart-define-from-file=env/local.json` (see env/README.md).
///
/// These values end up inside the built app: never put a real secret here.
class ApiConstants {
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://xxkw0uj9lb0az2zcgfexlkm0.31.97.100.33.sslip.io',
  );
  static const publicApiKey = String.fromEnvironment(
    'PUBLIC_API_KEY',
    defaultValue: '225be515d10e4aa1b3311c68f3cb1f4272868de00d57b173ada0a6baed611c90',
  );
}
