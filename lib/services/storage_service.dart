import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:rozcare/utils/backend_status.dart';

class StorageService {
  final Uuid _uuid = const Uuid();
  bool get _enabled => BackendStatus.isFirebaseAvailable;
  FirebaseStorage get _storage => FirebaseStorage.instance;

  Future<String?> uploadImage(File file, String path) async {
    if (!_enabled) {
      debugPrint('Storage upload skipped: backend not connected.');
      return null;
    }
    try {
      final String fileName = _uuid.v4();
      final Reference ref = _storage.ref().child('$path/$fileName.jpg');
      final UploadTask uploadTask =
          ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading image: $e');
      return null;
    }
  }
}
