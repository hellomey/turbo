import 'package:credential_manager/credential_manager.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The phone or browser side of passwordless sign-in: the Google account sheet and passkeys.
///
/// Android uses the Credential Manager, the web app uses WebAuthn (`navigator.credentials`) and Google Identity
/// Services, both through the `credential_manager` package. A `null` answer means the learner closed the sheet.
abstract interface class SignInPlatform {
  bool get supportsGoogle;
  bool get supportsPasskeys;

  /// A Google ID token for HeyMey's OAuth client, or null when the learner cancelled.
  Future<String?> googleIdToken();

  /// Creates a passkey from the server's WebAuthn creation options; returns the credential JSON for the server.
  Future<Map<String, dynamic>?> createPasskey(Map<String, dynamic> options);

  /// Signs with an existing passkey from the server's request options; returns the assertion JSON for the server.
  Future<Map<String, dynamic>?> getPasskey(Map<String, dynamic> options);
}

/// A sign-in sheet failed for a reason other than the learner closing it. [message] is safe to show.
class SignInPlatformException implements Exception {
  const SignInPlatformException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// The Web OAuth client ID (Google Cloud Console). Android uses it as the "server client ID" so the ID token's
/// audience is a client the API accepts (GOOGLE_OAUTH_CLIENT_IDS). Set with
/// `--dart-define=GOOGLE_WEB_CLIENT_ID=...`; empty hides "Continue with Google".
const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

class CredentialManagerSignIn implements SignInPlatform {
  CredentialManagerSignIn([CredentialManager? manager])
    : _manager = manager ?? CredentialManager();

  final CredentialManager _manager;
  Future<void>? _ready;

  bool get _platformOk =>
      kIsWeb || defaultTargetPlatform == TargetPlatform.android;

  @override
  bool get supportsGoogle => googleWebClientId.isNotEmpty && _platformOk;

  @override
  bool get supportsPasskeys => _platformOk && _manager.isSupportedPlatform;

  Future<void> _init() => _ready ??= _manager.init(
    preferImmediatelyAvailableCredentials: false,
    googleClientId: googleWebClientId.isEmpty ? null : googleWebClientId,
  );

  /// Codes the plugin uses when the learner closes the sheet (see CredentialException).
  static const _cancelled = {201, 301, 601};

  Future<T?> _guard<T>(Future<T?> Function() run, String failure) async {
    try {
      await _init();
      return await run();
    } on CredentialException catch (e) {
      if (_cancelled.contains(e.code)) return null;
      if (e.code == 207) {
        throw const SignInPlatformException(
          'Add a Google account to this phone first, then try again.',
        );
      }
      if (e.code == 209) {
        throw const SignInPlatformException(
          'Google Play services are needed for this. Use your email and password instead.',
        );
      }
      throw SignInPlatformException(failure);
    }
  }

  @override
  Future<String?> googleIdToken() => _guard(() async {
    final credential = await _manager.saveGoogleCredential(useButtonFlow: true);
    return credential?.idToken;
  }, 'Google sign-in did not open. Please try again.');

  @override
  Future<Map<String, dynamic>?> createPasskey(Map<String, dynamic> options) =>
      _guard(() async {
        final credential = await _manager.savePasskeyCredentials(
          request: CredentialCreationOptions.fromJson(options),
        );
        return _clean(credential.toJson());
      }, 'This phone could not create a passkey. Please try again.');

  @override
  Future<Map<String, dynamic>?> getPasskey(Map<String, dynamic> options) =>
      _guard(() async {
        final credentials = await _manager.getCredentials(
          passKeyOption: CredentialLoginOptions.fromJson(options),
        );
        final credential = credentials.publicKeyCredential;
        return credential == null ? null : _clean(credential.toJson());
      }, 'No passkey for HeyMey was found on this device.');
}

/// The plugin writes `null` for fields it does not have; the server's WebAuthn checks expect them absent, and
/// `clientExtensionResults` to be an object.
Map<String, dynamic> _clean(Map<String, dynamic> json) {
  Object? strip(Object? v) => switch (v) {
    final Map<String, dynamic> m => {
      for (final e in m.entries)
        if (e.value != null) e.key: strip(e.value),
    },
    final List<Object?> l => [for (final x in l) strip(x)],
    _ => v,
  };
  final out = strip(json)! as Map<String, dynamic>;
  out['clientExtensionResults'] ??= <String, dynamic>{};
  out['type'] ??= 'public-key';
  return out;
}

final signInPlatformProvider = Provider<SignInPlatform>(
  (ref) => CredentialManagerSignIn(),
);
