import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Loads runtime configuration for the provider mobile app.
///
/// Resolution order for every variable (highest precedence first):
///   1. `--dart-define=KEY=value` passed at build time.
///   2. `KEY=value` line in the bundled `.env` file (gitignored, see
///      `.env.example` for the full list).
///   3. Hard-coded default in [_get] / [_getBool].
///
/// `.env` is loaded once, at app start, by [AppEnv.load]. Calling [AppEnv]
/// before [load] completes will fall back to defaults / dart-defines only,
/// which is also the behaviour in unit and widget tests where dotenv is not
/// initialised.
class AppEnv {
  AppEnv._();

  /// Whether the `.env` asset has been successfully loaded.
  static bool get isLoaded => _isLoaded;
  static bool _isLoaded = false;

  /// Loads `.env` from the bundled assets. Safe to call more than once and
  /// safe to call when the file is missing — dart-defines and defaults are
  /// still honoured.
  static Future<void> load({String fileName = '.env'}) async {
    try {
      await dotenv.load(fileName: fileName);
      _isLoaded = true;
    } catch (error, stackTrace) {
      _isLoaded = false;
      if (kDebugMode) {
        debugPrint(
          'AppEnv: $fileName not loaded ($error). Falling back to '
          '--dart-define / defaults.',
        );
        debugPrintStack(stackTrace: stackTrace);
      }
    }
  }

  /// Returns the value of [key] from the `.env` asset, or the empty string
  /// when the file is not loaded or the key is missing. Compile-time values
  /// (`--dart-define=KEY=value`) are *not* consulted here — handle that at
  /// each call site so the dart-define key can stay a const literal.
  static String _dotenvValue(String key) {
    if (!_isLoaded) return '';
    return dotenv.maybeGet(key) ?? '';
  }

  /// Resolve a string with the precedence rules described on [AppEnv].
  static String _get({
    required String dartDefineValue,
    required String key,
    String defaultValue = '',
  }) {
    if (dartDefineValue.isNotEmpty) return dartDefineValue;
    final fromDotEnv = _dotenvValue(key);
    if (fromDotEnv.isNotEmpty) return fromDotEnv;
    return defaultValue;
  }

  /// Resolve a boolean with the precedence rules described on [AppEnv].
  ///
  /// [dartDefineProvided] should be `true` when the caller's
  /// `bool.fromEnvironment` had a real value (i.e. the dart-define was set).
  /// Distinguishing this from "default false" is impossible to detect at
  /// runtime, so callers pass whether the value came from dart-define.
  static bool _getBool({
    required bool dartDefineValue,
    required bool dartDefineProvided,
    required String key,
    bool defaultValue = false,
  }) {
    if (dartDefineProvided) return dartDefineValue;
    final raw = _dotenvValue(key).trim().toLowerCase();
    if (raw.isEmpty) return defaultValue;
    return raw == 'true' || raw == '1' || raw == 'yes' || raw == 'on';
  }

  /// QuotePro REST API base URL. Empty string means "use the platform-aware
  /// default" wired up in `HttpQuoteProApiClient.fromEnvironment`.
  static String get apiUrl => _get(
    dartDefineValue: const String.fromEnvironment('QUOTEPRO_API_URL'),
    key: 'QUOTEPRO_API_URL',
  );

  /// QuotePro client web URL (used to build deep links to the customer site).
  static String get clientUrl => _get(
    dartDefineValue: const String.fromEnvironment('QUOTEPRO_CLIENT_URL'),
    key: 'QUOTEPRO_CLIENT_URL',
  );

  /// iOS Google OAuth client ID.
  static String get googleIosClientId => _get(
    dartDefineValue: const String.fromEnvironment('GOOGLE_IOS_CLIENT_ID'),
    key: 'GOOGLE_IOS_CLIENT_ID',
  );

  /// Web (server) Google OAuth client ID. Required on Android.
  static String get googleServerClientId => _get(
    dartDefineValue: const String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID'),
    key: 'GOOGLE_SERVER_CLIENT_ID',
  );

  /// Sentry DSN. Empty string disables Sentry.
  static String get sentryDsn => _get(
    dartDefineValue: const String.fromEnvironment('SENTRY_DSN'),
    key: 'SENTRY_DSN',
  );

  /// PostHog API key. Empty string disables PostHog analytics.
  static String get posthogApiKey => _get(
    dartDefineValue: const String.fromEnvironment('POSTHOG_API_KEY'),
    key: 'POSTHOG_API_KEY',
  );

  /// PostHog host. Defaults to PostHog Cloud (US).
  static String get posthogHost => _get(
    dartDefineValue: const String.fromEnvironment('POSTHOG_HOST'),
    key: 'POSTHOG_HOST',
    defaultValue: 'https://us.i.posthog.com',
  );

  /// Whether the legacy phone OTP / WhatsApp pathway is exposed in the UI.
  static bool get phoneVerificationEnabled => _getBool(
    dartDefineValue: const bool.fromEnvironment(
      'PHONE_VERIFICATION_ENABLED',
      defaultValue: false,
    ),
    dartDefineProvided: const bool.hasEnvironment('PHONE_VERIFICATION_ENABLED'),
    key: 'PHONE_VERIFICATION_ENABLED',
  );
}
