import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/config.dart';

/// A problem with a message that is safe to show to the user.
class GoogleLoginException implements Exception {
  final String message;
  GoogleLoginException(this.message);
}

/// Opens the Google account window. The ID token it returns goes to our
/// backend, which checks it with Google's library before trusting it.
class GoogleLogin {
  const GoogleLogin();

  // initialize() may only be called once, so we keep its result.
  static Future<void>? _ready;

  /// Returns null when the user closes the window.
  Future<String?> getIdToken() async {
    if (googleServerClientId.isEmpty) {
      throw GoogleLoginException("Google sign-in isn't set up yet");
    }
    // In a browser Google only allows its own button, so this is phone only.
    if (kIsWeb || !GoogleSignIn.instance.supportsAuthenticate()) {
      throw GoogleLoginException('Google sign-in only works in the phone app.');
    }
    try {
      await (_ready ??= GoogleSignIn.instance.initialize(
        serverClientId: googleServerClientId,
      ));
      final account = await GoogleSignIn.instance.authenticate();
      return account.authentication.idToken;
    } on GoogleSignInException catch (e) {
      // Android also says "canceled" when the package name or SHA-1 in Google
      // Cloud is wrong, so write the details in the "flutter run" terminal.
      debugPrint('Google sign-in: ${e.code.name} ${e.description ?? ''}');
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      throw GoogleLoginException('Google sign-in failed. Please try again.');
    }
  }
}
