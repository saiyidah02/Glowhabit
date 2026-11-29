import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static final GoogleSignIn _googleSignIn =
      GoogleSignIn.instance;

  static final Future<void> _initialization =
      _googleSignIn.initialize();

  Future<UserCredential> signInWithGoogle() async {
    await _initialization;

    final googleUser =
        await _googleSignIn.authenticate();

    final googleAuth = googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    return FirebaseAuth.instance
        .signInWithCredential(credential);
  }
}