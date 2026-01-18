import 'package:flutter/foundation.dart';
import '../models/routine_model.dart';
import '../models/log_model.dart';

class SummaryStats {
  final int completed;
  final int missed;
  final int pending;

  SummaryStats({this.completed = 0, this.missed = 0, this.pending = 0});
}

class SummaryProvider extends ChangeNotifier {
  // Logic to aggregate data from RoutineProvider
  // In a real app with big data, this might need optimized queries.
  // For MVP, we can compute from the lists in RoutineProvider.

  Map<String, SummaryStats> _userStats = {}; // userId -> Stats

  Map<String, SummaryStats> get userStats => _userStats;

  void updateStats(List<RoutineModel> routines, List<RoutineLogModel> logs,
      List<String> memberIds) {
    final Map<String, SummaryStats> newStats = {};

    // Initialize for all members
    for (var uid in memberIds) {
      newStats[uid] = SummaryStats();
    }

    // Filter routines for today? All routines are daily for MVP.
    // We need to count for each user based on assigned routines.

    // 1. Group routines by assigned user
    // 2. For each routine, check the log for today.

    for (var uid in memberIds) {
      int completed = 0;
      int missed = 0;
      int pending = 0;

      final userRoutines =
          routines.where((r) => r.assignedUserId == uid).toList();

      for (var routine in userRoutines) {
        final log = logs.firstWhere((l) => l.routineId == routine.id,
            orElse: () => RoutineLogModel(
                id: '',
                routineId: '',
                groupId: '',
                userId: '',
                date: '',
                status: RoutineStatus.pending,
                timestamp: DateTime.now()));

        if (log.id.isNotEmpty) {
          if (log.status == RoutineStatus.completed) completed++;
          if (log.status == RoutineStatus.missed) missed++;
          if (log.status == RoutineStatus.pending) {
            // Check implicit missed
            if (_isImplicitlyMissed(routine)) {
              missed++;
            } else {
              pending++;
            }
          }
        } else {
          // No log yet
          if (_isImplicitlyMissed(routine)) {
            missed++;
          } else {
            pending++;
          }
        }
      }

      newStats[uid] =
          SummaryStats(completed: completed, missed: missed, pending: pending);
    }

    _userStats = newStats;
    notifyListeners();
  }

  bool _isImplicitlyMissed(RoutineModel routine) {
    final now = DateTime.now();
    final timeParts = routine.time.split(':');
    final routineTime = DateTime(now.year, now.month, now.day,
        int.parse(timeParts[0]), int.parse(timeParts[1]));
    final deadline =
        routineTime.add(Duration(minutes: routine.gracePeriodMinutes));
    return now.isAfter(deadline);
  }
}
