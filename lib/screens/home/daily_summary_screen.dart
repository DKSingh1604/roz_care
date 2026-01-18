import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/group_provider.dart';
import '../../providers/routine_provider.dart';
import '../../providers/summary_provider.dart';
import '../../models/log_model.dart';
import '../../models/routine_model.dart';
import '../../theme.dart';

class DailySummaryScreen extends StatelessWidget {
  const DailySummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final groupProvider = context.watch<GroupProvider>();
    final routineProvider = context.watch<RoutineProvider>();
    // final summaryProvider = context.watch<SummaryProvider>(); // Unused directly

    final group = groupProvider.selectedGroup;
    if (group == null) {
      return const Scaffold(body: Center(child: Text('No group selected')));
    }

    // Compute stats
    final members = group.members.keys.toList();
    final routines = routineProvider.routines;
    final logs = routineProvider.todaysLogs;

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Summary')),
      body: ListView.builder(
        padding: AppSpacing.paddingMd,
        itemCount: members.length,
        itemBuilder: (context, index) {
          final uid = members[index];
          // Stats for this user
          final userRoutines =
              routines.where((r) => r.assignedUserId == uid).toList();

          int completed = 0;
          int missed = 0;
          int pending = 0;

          for (var routine in userRoutines) {
            final log = logs.firstWhere((l) => l.routineId == routine.id,
                orElse: () => createEmptyLog());

            if (log.id.isNotEmpty) {
              // Log exists
              if (log.status.name == 'completed')
                completed++;
              else if (log.status.name == 'missed')
                missed++;
              else {
                if (isImplicitlyMissed(routine))
                  missed++;
                else
                  pending++;
              }
            } else {
              // No log
              if (isImplicitlyMissed(routine))
                missed++;
              else
                pending++;
            }
          }

          return Card(
            child: Padding(
              padding: AppSpacing.paddingMd,
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColors.primaryContainer,
                        child: Text(uid.substring(0, 1).toUpperCase()),
                      ),
                      const SizedBox(width: 16),
                      Text('User ${uid.substring(0, 5)}...',
                          style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatItem(
                          icon: Icons.check_circle,
                          color: AppColors.primary,
                          count: completed,
                          label: 'Done'),
                      _StatItem(
                          icon: Icons.cancel,
                          color: AppColors.error,
                          count: missed,
                          label: 'Missed'),
                      _StatItem(
                          icon: Icons.hourglass_empty,
                          color: Colors.orange,
                          count: pending,
                          label: 'Pending'),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  bool isImplicitlyMissed(RoutineModel routine) {
    final now = DateTime.now();
    final timeParts = routine.time.split(':');
    final routineTime = DateTime(now.year, now.month, now.day,
        int.parse(timeParts[0]), int.parse(timeParts[1]));
    final deadline =
        routineTime.add(Duration(minutes: routine.gracePeriodMinutes));
    return now.isAfter(deadline);
  }
}

// Helper widget
class _StatItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final int count;
  final String label;

  const _StatItem(
      {required this.icon,
      required this.color,
      required this.count,
      required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          count.toString(),
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

RoutineLogModel createEmptyLog() {
  return RoutineLogModel(
      id: '',
      routineId: '',
      groupId: '',
      userId: '',
      date: '',
      status: RoutineStatus.pending,
      timestamp: DateTime.now());
}
