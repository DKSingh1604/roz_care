import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:rozcare/utils/backend_status.dart';

class AuthService {
  bool get _enabled => BackendStatus.isFirebaseAvailable;
  FirebaseAuth get _auth => FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

  // Stream of auth changes
  Stream<User?> get authStateChanges =>
      _enabled ? _auth.authStateChanges() : Stream<User?>.value(null);

  // Current user
  User? get currentUser => _enabled ? _auth.currentUser : null;

  // Sign in with email and password
  Future<User?> signInWithEmail(String email, String password) async {
    if (!_enabled) {
      final ex = Exception(
          'Backend not connected. Open the Firebase panel in Dreamflow to complete setup.');
      debugPrint('Error signing in: $ex');
      throw ex;
    }
    try {
      final credential = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return credential.user;
    } catch (e) {
      debugPrint('Error signing in: $e');
      rethrow;
    }
  }

  // Sign up with email and password
  Future<User?> signUpWithEmail(String email, String password) async {
    if (!_enabled) {
      final ex = Exception(
          'Backend not connected. Open the Firebase panel in Dreamflow to complete setup.');
      debugPrint('Error signing up: $ex');
      throw ex;
    }
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      return credential.user;
    } catch (e) {
      debugPrint('Error signing up: $e');
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    if (!_enabled) return;
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e) {
      debugPrint('Error signing out: $e');
    }
  }

  // Sign in with Google
  Future<User?> signInWithGoogle() async {
    if (!_enabled) {
      final ex = Exception(
          'Backend not connected. Open the Firebase panel in Dreamflow to complete setup.');
      debugPrint('Error signing in with Google: $ex');
      throw ex;
    }
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // User canceled

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await _auth.signInWithCredential(credential);
      return userCredential.user;
    } catch (e) {
      debugPrint('Error signing in with Google: $e');
      rethrow;
    }
  }
}
