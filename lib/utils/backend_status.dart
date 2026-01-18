import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Utility to detect if Firebase backend is configured/initialized.
class BackendStatus {
  const BackendStatus._();

  static bool get isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (e) {
      debugPrint('BackendStatus check failed: $e');
      return false;
    }
  }
}
