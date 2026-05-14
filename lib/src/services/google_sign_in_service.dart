import 'package:google_sign_in/google_sign_in.dart';

/// Result of a successful Google sign-in flow on the device.
class GoogleSignInResult {
  const GoogleSignInResult({
    required this.idToken,
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  final String idToken;
  final String email;
  final String? displayName;
  final String? photoUrl;
}

/// Raised when the Google sign-in flow cannot complete or returns no ID token.
class GoogleSignInFailure implements Exception {
  GoogleSignInFailure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => 'GoogleSignInFailure($code): $message';
}

/// Wraps the [GoogleSignIn] singleton so it can be mocked in tests and so
/// initialisation is performed lazily.
abstract class GoogleSignInService {
  Future<GoogleSignInResult> signIn();
  Future<void> signOut();
}

class GoogleIdentityServiceConfig {
  const GoogleIdentityServiceConfig({this.iosClientId, this.serverClientId});

  /// iOS OAuth client ID. Required on iOS unless provided via Info.plist.
  final String? iosClientId;

  /// Web OAuth client ID. Used as the audience for the ID token returned to
  /// the backend; required on Android (and recommended elsewhere).
  final String? serverClientId;
}

class DefaultGoogleSignInService implements GoogleSignInService {
  DefaultGoogleSignInService({
    required this.config,
    GoogleSignIn? googleSignIn,
  }) : _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final GoogleIdentityServiceConfig config;
  final GoogleSignIn _googleSignIn;
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) {
      return;
    }
    await _googleSignIn.initialize(
      clientId: config.iosClientId,
      serverClientId: config.serverClientId,
    );
    _initialized = true;
  }

  @override
  Future<GoogleSignInResult> signIn() async {
    await _ensureInitialized();

    if (!_googleSignIn.supportsAuthenticate()) {
      throw GoogleSignInFailure(
        'Google sign-in is not supported on this platform.',
        code: 'unsupported',
      );
    }

    final GoogleSignInAccount account;
    try {
      account = await _googleSignIn.authenticate();
    } on GoogleSignInException catch (error) {
      throw GoogleSignInFailure(
        error.description ?? 'Google sign-in was cancelled or failed.',
        code: error.code.name,
      );
    }

    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw GoogleSignInFailure(
        'Google sign-in did not return an ID token. Make sure '
        'GOOGLE_OAUTH_CLIENT_IDS includes the configured server (web) client.',
        code: 'missing_id_token',
      );
    }

    return GoogleSignInResult(
      idToken: idToken,
      email: account.email,
      displayName: account.displayName,
      photoUrl: account.photoUrl,
    );
  }

  @override
  Future<void> signOut() async {
    if (!_initialized) {
      return;
    }
    await _googleSignIn.signOut();
  }
}
