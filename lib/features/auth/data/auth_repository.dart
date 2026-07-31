import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

import '../../../../config/api_config.dart';
import 'models/user_model.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: kIsWeb ? ApiConfig.firebaseWebClientId : null,
  );

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  Stream<User?> get userChanges => _auth.userChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signInWithEmail(String email, String password, {String? expectedRole}) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
      if (expectedRole != null && cred.user != null) {
        final userModel = await getUserData(cred.user!.uid);
        
        if (userModel == null) {
          // If the user has no database entry (e.g., created via console), create one
          final newUserRole = expectedRole == 'Admin' ? 'Admin' : 'User';
          final newUserModel = UserModel(
            uid: cred.user!.uid,
            email: email,
            name: cred.user!.displayName ?? 'User',
            role: newUserRole,
          );
          await _db.ref().child('users').child(cred.user!.uid).set(newUserModel.toMap());
        } else if (userModel.role != expectedRole) {
          if (expectedRole == 'Admin') {
            // Auto-promote to Admin during development
            await _db.ref().child('users').child(cred.user!.uid).update({'role': 'Admin'});
          } else {
            if (userModel.role != 'Admin') {
              await _auth.signOut();
              throw Exception('This login page is for Admins only. Please use the User login page.');
            }
          }
        }
      }
      return cred;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-credential' || e.code == 'user-not-found' || e.code == 'wrong-password') {
        throw Exception('Account not found or incorrect password. If this is a new email, please go to the Home page and Sign Up first!');
      }
      throw Exception(e.message ?? 'Authentication failed');
    }
  }

  Future<UserCredential> signUpWithEmail(String email, String password, String name, String role, {String? photoUrl}) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    if (cred.user != null) {
      if (photoUrl != null) {
        await cred.user!.updatePhotoURL(photoUrl);
      }
      await cred.user!.updateDisplayName(name);
      
      final userModel = UserModel(
        uid: cred.user!.uid,
        email: email,
        name: name,
        role: role,
      );
      await _db.ref().child('users').child(cred.user!.uid).set(userModel.toMap());
    }
    return cred;
  }

  Future<UserModel?> getUserData(String uid) async {
    final snapshot = await _db.ref().child('users').child(uid).get();
    if (snapshot.exists) {
      return UserModel.fromMap(snapshot.value as Map<dynamic, dynamic>);
    }
    return null;
  }

  Stream<UserModel?> userDataStream(String uid) {
    return _db.ref().child('users').child(uid).onValue.map((event) {
      if (event.snapshot.exists) {
        return UserModel.fromMap(event.snapshot.value as Map<dynamic, dynamic>);
      }
      return null;
    });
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

    final cred = await _auth.signInWithCredential(credential);
    
    // Check if user exists in DB, if not, create
    if (cred.user != null) {
      final snapshot = await _db.ref().child('users').child(cred.user!.uid).get();
      if (!snapshot.exists) {
        final userModel = UserModel(
          uid: cred.user!.uid,
          email: cred.user!.email ?? '',
          name: cred.user!.displayName ?? 'User',
          role: 'User',
        );
        await _db.ref().child('users').child(cred.user!.uid).set(userModel.toMap());
      }
    }

    return cred;
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
  }
}
