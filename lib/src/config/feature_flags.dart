import 'package:flutter_riverpod/flutter_riverpod.dart' show Provider;

import 'app_env.dart';

/// Runtime feature flags for the provider mobile app.
///
/// Defaults are tuned for production: phone OTP verification is OFF until a
/// paid WhatsApp Cloud API number is wired up. Flip individual flags via the
/// project `.env` file (see `.env.example`) or
/// `--dart-define=PHONE_VERIFICATION_ENABLED=true` at build time.
class FeatureFlags {
  const FeatureFlags({this.phoneVerificationEnabled = false});

  /// Whether the phone-number + WhatsApp OTP pathway is exposed to users.
  ///
  /// When `false`:
  /// * The "Log in with phone" CTA is hidden on the welcome screen.
  /// * The phone+PIN form on the sign-in screen is hidden (Google only).
  /// * Any router redirect that would push the user to `/account/phone`
  ///   sends them to `/sign-in` instead.
  final bool phoneVerificationEnabled;

  /// Reads the active flag set from [AppEnv] (which itself merges `.env`,
  /// `--dart-define` overrides, and built-in defaults).
  factory FeatureFlags.fromEnvironment() {
    return FeatureFlags(
      phoneVerificationEnabled: AppEnv.phoneVerificationEnabled,
    );
  }
}

/// Riverpod provider for the active [FeatureFlags] instance.
///
/// Bootstrap (`main.dart`) overrides this with values pulled from
/// [FeatureFlags.fromEnvironment]. Tests can override it with whatever
/// configuration they need.
final featureFlagsProvider = Provider<FeatureFlags>((ref) {
  return const FeatureFlags();
});
