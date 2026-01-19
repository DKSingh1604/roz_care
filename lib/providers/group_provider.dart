import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../services/firestore_service.dart';
import '../models/group_model.dart';

class GroupProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;

  List<GroupModel> _userGroups = [];
  GroupModel? _selectedGroup;
  bool _isLoading = false;
  StreamSubscription<List<GroupModel>>? _groupSubscription;

  GroupProvider(this._firestoreService);

  List<GroupModel> get userGroups => _userGroups;
  GroupModel? get selectedGroup => _selectedGroup;
  bool get isLoading => _isLoading;

  void listenToGroups(List<String> groupIds) {
    _groupSubscription?.cancel();
    _groupSubscription = null;

    if (groupIds.isEmpty) {
      _userGroups = [];
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    _groupSubscription =
        _firestoreService.getUserGroupsStream(groupIds).listen((groups) {
      _userGroups = groups;
      if (_selectedGroup == null && groups.isNotEmpty) {
        _selectedGroup = groups.first; // Default to first group
      } else if (_selectedGroup != null) {
        // Update selected group data if it exists in the list
        final updatedGroup = groups.firstWhere(
            (g) => g.id == _selectedGroup!.id,
            orElse: () => groups.first);
        _selectedGroup = updatedGroup;
      }
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      debugPrint("Error listening to groups: $e");
      _isLoading = false;
      notifyListeners();
      _groupSubscription?.cancel(); // Stop retrying on fatal error
      _groupSubscription = null;
    });
  }

  @override
  void dispose() {
    _groupSubscription?.cancel();
    super.dispose();
  }

  void selectGroup(String groupId) {
    if (_userGroups.any((g) => g.id == groupId)) {
      _selectedGroup = _userGroups.firstWhere((g) => g.id == groupId);
      notifyListeners();
    }
  }

  Future<void> createGroup(String name, String userId) async {
    debugPrint('GroupProvider: createGroup called for $name by $userId');
    _isLoading = true;
    notifyListeners();

    try {
      final String groupId =
          const Uuid().v4().substring(0, 8).toUpperCase(); // 8 char code
      debugPrint('GroupProvider: Generated groupId: $groupId');

      final newGroup = GroupModel(
        id: groupId,
        name: name,
        createdBy: userId,
        members: {userId: 'admin'},
        createdAt: DateTime.now(),
      );

      // Create group first
      debugPrint('GroupProvider: Creating group document...');
      await _firestoreService.createGroup(newGroup);
      debugPrint('GroupProvider: Group document created successfully');

      // Update user's groupIds directly without transaction
      debugPrint('GroupProvider: Fetching user document...');
      final user = await _firestoreService.getUser(userId);
      if (user != null) {
        debugPrint('GroupProvider: User found, updating groupIds...');
        final updatedGroupIds = [...user.groupIds, groupId];
        await _firestoreService.updateUser(
          user.copyWith(groupIds: updatedGroupIds),
        );
        debugPrint('GroupProvider: User updated successfully');
      } else {
        debugPrint('GroupProvider: ERROR - User not found!');
        throw Exception('User not found');
      }
      debugPrint('GroupProvider: createGroup completed successfully');
    } catch (e, stackTrace) {
      debugPrint('GroupProvider: Error creating group: $e');
      debugPrint('StackTrace: $stackTrace');
      rethrow;
    } finally {
      debugPrint('GroupProvider: Setting isLoading to false');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> joinGroup(String groupId, String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firestoreService.joinGroup(groupId, userId, 'member');
    } catch (e) {
      debugPrint('Error joining group: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
