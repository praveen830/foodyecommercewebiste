import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

import '../../../../config/api_config.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: kIsWeb ? ApiConfig.firebaseWebClientId : null,
  );

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signInWithEmail(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> signUpWithEmail(String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      debugPrint("------------ FIREBASE AUTH ------------");
      debugPrint("Attempting to send verification email to: ${user.email}");
      await user.sendEmailVerification();
      debugPrint("SUCCESS: Firebase accepted the request and sent the email!");
      debugPrint("---------------------------------------");
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    debugPrint("------------ FIREBASE AUTH ------------");
    debugPrint("Attempting to send password reset email to: $email");
    await _auth.sendPasswordResetEmail(email: email);
    debugPrint("SUCCESS: Firebase accepted the password reset request!");
    debugPrint("---------------------------------------");
  }

  Future<UserCredential?> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null; // user canceled

    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
    final OAuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return await _auth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
  }
}
