import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final FirestoreService _firestoreService;

  User? _firebaseUser;
  UserModel? _userModel;
  StreamSubscription? _userSubscription;

  AuthProvider(this._authService, this._firestoreService) {
    _init();
  }

  User? get firebaseUser => _firebaseUser;
  UserModel? get userModel => _userModel;
  bool get isAuthenticated => _firebaseUser != null;

  void _init() {
    _authService.authStateChanges.listen((User? user) {
      _firebaseUser = user;
      if (user != null) {
        notifyListeners(); // Notify immediately so router can redirect
        _subscribeToUser(user.uid);
      } else {
        _userModel = null;
        _userSubscription?.cancel();
        notifyListeners();
      }
    });
  }

  void _subscribeToUser(String uid) {
    _userSubscription?.cancel();
    _userSubscription =
        _firestoreService.getUserStream(uid).listen((userModel) {
      _userModel = userModel;
      notifyListeners();
    }, onError: (e) {
      debugPrint('Error fetching user model: $e');
    });
  }

  Future<void> signIn(String email, String password) async {
    try {
      await _authService.signInWithEmail(email, password);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signUp(
      String email, String password, String name, String timezone) async {
    try {
      User? user = await _authService.signUpWithEmail(email, password);
      if (user != null) {
        final newUser = UserModel(
          uid: user.uid,
          name: name,
          email: email,
          timezone: timezone,
          groupIds: [],
          createdAt: DateTime.now(),
        );
        await _firestoreService.createUser(newUser);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }
}
