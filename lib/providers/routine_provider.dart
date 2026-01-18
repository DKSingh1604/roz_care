import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import '../models/routine_model.dart';
import '../models/log_model.dart';

class RoutineProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;
  final StorageService _storageService;
  final NotificationService _notificationService;

  List<RoutineModel> _routines = [];
  List<RoutineLogModel> _todaysLogs = [];
  bool _isLoading = false;

  RoutineProvider(
    this._firestoreService,
    this._storageService,
    this._notificationService,
  );

  List<RoutineModel> get routines => _routines;
  List<RoutineLogModel> get todaysLogs => _todaysLogs;
  bool get isLoading => _isLoading;

  void listenToRoutines(String groupId) {
    _firestoreService.getGroupRoutinesStream(groupId).listen((routines) {
      _routines = routines;
      _scheduleReminders(routines);
      notifyListeners();
    });

    final String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _firestoreService.getDailyLogsStream(groupId, today).listen((logs) {
      _todaysLogs = logs;
      notifyListeners();
    });
  }

  void _scheduleReminders(List<RoutineModel> routines) {
    // Basic logic: schedule local notification for each routine
    // Note: In a real app, you'd check if it's already completed today before notifying.
    // For MVP, simplistic scheduling.
    _notificationService.cancelAllNotifications();
    for (var routine in routines) {
      // Create a unique integer ID from string hash or similar
      int id = routine.id.hashCode;
      final parts = routine.time.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);

      _notificationService.scheduleDailyReminder(
        id: id,
        title: 'Time for ${routine.title}',
        body: 'Please mark your routine as completed.',
        hour: hour,
        minute: minute,
      );
    }
  }

  RoutineStatus getRoutineStatus(String routineId) {
    final log = _todaysLogs.firstWhere((l) => l.routineId == routineId,
        orElse: () => RoutineLogModel(
            id: '',
            routineId: '',
            groupId: '',
            userId: '',
            date: '',
            status: RoutineStatus.pending,
            timestamp: DateTime.now()));

    // Check for "Missed" logic if pending
    if (log.id.isEmpty) {
      // If no log exists yet
      // We need to check if time + grace period has passed.
      // This requires the routine object.
      final routine = _routines.firstWhere((r) => r.id == routineId,
          orElse: () => throw Exception('Routine not found'));
      final now = DateTime.now();
      final timeParts = routine.time.split(':');
      final routineTime = DateTime(now.year, now.month, now.day,
          int.parse(timeParts[0]), int.parse(timeParts[1]));
      final deadline =
          routineTime.add(Duration(minutes: routine.gracePeriodMinutes));

      if (now.isAfter(deadline)) {
        return RoutineStatus.missed;
      }
      return RoutineStatus.pending;
    }

    return log.status;
  }

  Future<void> addRoutine(RoutineModel routine) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _firestoreService.createRoutine(routine);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markRoutine({
    required String routineId,
    required String groupId,
    required String userId,
    required RoutineStatus status,
    File? imageFile,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      String? imageUrl;
      if (imageFile != null) {
        imageUrl = await _storageService.uploadImage(
            imageFile, 'routine_logs/$groupId');
      }

      final String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final logId = const Uuid().v4();

      final log = RoutineLogModel(
        id: logId,
        routineId: routineId,
        groupId: groupId,
        userId: userId,
        date: today,
        status: status,
        timestamp: DateTime.now(),
        imageUrl: imageUrl,
      );

      await _firestoreService.logRoutine(log);
    } catch (e) {
      debugPrint('Error marking routine: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> snoozeRoutine(String routineId, int minutes) async {
    // Local snooze
    final routine = _routines.firstWhere((r) => r.id == routineId);
    await _notificationService.scheduleSnooze(
        id: routineId.hashCode + 1000, // Offset to avoid conflict
        title: 'Snoozed: ${routine.title}',
        body: 'Time to complete your routine.',
        minutes: minutes);
  }
}
