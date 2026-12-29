import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static final Future<void> _initialization = _googleSignIn.initialize();

  // Used only when the user taps Continue with Google.
  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      return FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
    }

    await _initialization;
    final googleUser = await _googleSignIn.authenticate();
    final idToken = googleUser.authentication.idToken;

    if (idToken == null || idToken.isEmpty) {
      throw FirebaseAuthException(
        code: 'missing-google-id-token',
        message: 'Google did not return an ID token. Please try again.',
      );
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);
    return FirebaseAuth.instance.signInWithCredential(credential);
  }

  // Only explicit logout should end the Firebase session.
  // Never disconnect/revoke Google access or delete an account.
  static Future<void>? _signOutInProgress;

  Future<void> signOut() {
    return _signOutInProgress ??= _performSignOut().whenComplete(() {
      _signOutInProgress = null;
    });
  }

  Future<void> _performSignOut() async {
    try {
      if (!kIsWeb) {
        await _initialization;
        await _googleSignIn.signOut();
      }
    } catch (error) {
      // Even if the Google SDK cannot clear its local session, the user
      // must still be able to sign out of GlowHabit.
      debugPrint('Google sign-out warning: $error');
    } finally {
      await FirebaseAuth.instance.signOut();
    }
  }
}
