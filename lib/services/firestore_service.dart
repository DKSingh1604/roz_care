import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:rozcare/utils/backend_status.dart';
import '../models/user_model.dart';
import '../models/group_model.dart';
import '../models/routine_model.dart';
import '../models/log_model.dart';

class FirestoreService {
  bool get _enabled => BackendStatus.isFirebaseAvailable;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  FirestoreService() {
    try {
      if (_enabled) {
        // Persistence can cause 'hanging' writes in dev if schema changes or during hot restarts.
        // Disabling it for debugging connectivity issues.
        _db.settings = const Settings(persistenceEnabled: false);
      }
    } catch (e) {
      debugPrint('Firestore settings init failed: $e');
    }
  }

  // ==================== USER ====================

  Future<void> createUser(UserModel user) async {
    if (!_enabled)
      throw Exception(
          'Backend not connected. Open the Firebase panel in Dreamflow to complete setup.');
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    if (!_enabled) return null;
    try {
      debugPrint('FirestoreService: Fetching user $uid');
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        debugPrint('FirestoreService: User found');
        return UserModel.fromMap(doc.data()!);
      }
      debugPrint('FirestoreService: User not found');
      return null;
    } catch (e) {
      debugPrint('FirestoreService: Error in getUser: $e');
      rethrow;
    }
  }

  Stream<UserModel> getUserStream(String uid) {
    if (!_enabled) return const Stream<UserModel>.empty();
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) throw Exception('User not found');
      return UserModel.fromMap(doc.data()!);
    });
  }

  Future<void> updateUser(UserModel user) async {
    if (!_enabled)
      throw Exception(
          'Backend not connected. Open the Firebase panel in Dreamflow to complete setup.');
    try {
      debugPrint('FirestoreService: Updating user ${user.uid}');
      await _db.collection('users').doc(user.uid).update(user.toMap());
      debugPrint('FirestoreService: User updated successfully');
    } catch (e) {
      debugPrint('FirestoreService: Error in updateUser: $e');
      rethrow;
    }
  }

  // ==================== GROUP ====================

  Future<void> createGroup(GroupModel group) async {
    if (!_enabled)
      throw Exception(
          'Backend not connected. Open the Firebase panel in Dreamflow to complete setup.');
    try {
      debugPrint('FirestoreService: Starting createGroup for ${group.id}');

      // Ensure network is enabled
      await _db.enableNetwork();

      await _db
          .collection('groups')
          .doc(group.id)
          .set(group.toMap())
          .timeout(const Duration(seconds: 15), onTimeout: () {
        throw Exception(
            'Connection timed out. Check your internet or firewall.');
      });

      debugPrint('FirestoreService: createGroup completed successfully');
    } catch (e) {
      debugPrint('FirestoreService: Error in createGroup: $e');
      rethrow;
    }
  }

  Future<GroupModel?> getGroup(String groupId) async {
    if (!_enabled) return null;
    final doc = await _db.collection('groups').doc(groupId).get();
    if (doc.exists) {
      return GroupModel.fromMap(doc.data()!);
    }
    return null;
  }

  Stream<List<GroupModel>> getUserGroupsStream(List<String> groupIds) {
    if (!_enabled || groupIds.isEmpty) return Stream.value([]);
    return _db
        .collection('groups')
        .where(FieldPath.documentId, whereIn: groupIds)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => GroupModel.fromMap(doc.data()))
            .toList());
  }

  Stream<GroupModel> getGroupStream(String groupId) {
    if (!_enabled) return const Stream<GroupModel>.empty();
    return _db.collection('groups').doc(groupId).snapshots().map((doc) {
      if (!doc.exists) throw Exception('Group not found');
      return GroupModel.fromMap(doc.data()!);
    });
  }

  Future<void> joinGroup(String groupId, String userId, String role) async {
    if (!_enabled)
      throw Exception(
          'Backend not connected. Open the Firebase panel in Dreamflow to complete setup.');
    await _db.runTransaction((transaction) async {
      final groupRef = _db.collection('groups').doc(groupId);
      final userRef = _db.collection('users').doc(userId);

      final groupDoc = await transaction.get(groupRef);
      final userDoc = await transaction.get(userRef);

      if (!groupDoc.exists) throw Exception('Group not found');
      if (!userDoc.exists) throw Exception('User not found');

      final Map<String, dynamic> members =
          Map.from(groupDoc.data()!['members']);
      members[userId] = role;

      final List<String> groupIds =
          List.from(userDoc.data()!['groupIds'] ?? []);
      if (!groupIds.contains(groupId)) {
        groupIds.add(groupId);
      }

      transaction.update(groupRef, {'members': members});
      transaction.update(userRef, {'groupIds': groupIds});
    });
  }

  // ==================== ROUTINE ====================

  Future<void> createRoutine(RoutineModel routine) async {
    if (!_enabled)
      throw Exception(
          'Backend not connected. Open the Firebase panel in Dreamflow to complete setup.');
    await _db.collection('routines').doc(routine.id).set(routine.toMap());
  }

  Stream<List<RoutineModel>> getGroupRoutinesStream(String groupId) {
    if (!_enabled) return Stream.value([]);
    return _db
        .collection('routines')
        .where('groupId', isEqualTo: groupId)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RoutineModel.fromMap(doc.data()))
            .toList());
  }

  Future<void> updateRoutine(RoutineModel routine) async {
    if (!_enabled)
      throw Exception(
          'Backend not connected. Open the Firebase panel in Dreamflow to complete setup.');
    await _db.collection('routines').doc(routine.id).update(routine.toMap());
  }

  // ==================== LOGS ====================

  Future<void> logRoutine(RoutineLogModel log) async {
    if (!_enabled)
      throw Exception(
          'Backend not connected. Open the Firebase panel in Dreamflow to complete setup.');
    await _db.collection('routineLogs').doc(log.id).set(log.toMap());
  }

  Stream<List<RoutineLogModel>> getDailyLogsStream(
      String groupId, String date) {
    if (!_enabled) return Stream.value([]);
    return _db
        .collection('routineLogs')
        .where('groupId', isEqualTo: groupId)
        .where('date', isEqualTo: date)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RoutineLogModel.fromMap(doc.data()))
            .toList());
  }

  // Get logs for a specific routine to check history
  Future<List<RoutineLogModel>> getRoutineHistory(String routineId,
      {int limit = 10}) async {
    if (!_enabled) return [];
    final snapshot = await _db
        .collection('routineLogs')
        .where('routineId', isEqualTo: routineId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs
        .map((doc) => RoutineLogModel.fromMap(doc.data()))
        .toList();
  }
}
