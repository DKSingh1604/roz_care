import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/routine_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/routine_model.dart';
import '../../models/log_model.dart';
import '../../theme.dart';

class RoutineDetailScreen extends StatelessWidget {
  final String routineId;

  const RoutineDetailScreen({super.key, required this.routineId});

  @override
  Widget build(BuildContext context) {
    final routineProvider = context.watch<RoutineProvider>();
    final routine = routineProvider.routines.firstWhere(
      (r) => r.id == routineId,
      orElse: () => RoutineModel(
          id: '',
          groupId: '',
          title: 'Not Found',
          type: RoutineType.custom,
          assignedUserId: '',
          time: '',
          gracePeriodMinutes: 0,
          isActive: false,
          createdAt: DateTime.now()),
    );

    if (routine.id.isEmpty) {
      return const Scaffold(body: Center(child: Text('Routine not found')));
    }

    final status = routineProvider.getRoutineStatus(routineId);
    final user = context.watch<AuthProvider>().userModel;
    final isAssignedUser = user?.uid == routine.assignedUserId;

    return Scaffold(
      appBar: AppBar(title: const Text('Routine Detail')),
      body: Padding(
        padding: AppSpacing.paddingLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: AppSpacing.paddingLg,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                children: [
                  Icon(
                    _getIconForType(routine.type),
                    size: 48,
                    color: AppColors.onPrimaryContainer,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    routine.title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.onPrimaryContainer,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Every day at ${routine.time}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.onPrimaryContainer.withOpacity(0.8),
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildInfoRow(context, 'Status', status.name.toUpperCase()),
            const SizedBox(height: 16),
            _buildInfoRow(context, 'Assigned To',
                'User ${routine.assignedUserId.substring(0, 5)}...'),
            if (routine.notes != null && routine.notes!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildInfoRow(context, 'Notes', routine.notes!),
            ],
            const Spacer(),
            if (status == RoutineStatus.pending && isAssignedUser) ...[
              ElevatedButton.icon(
                onPressed: () => context.push('/mark-routine/${routine.id}'),
                icon: const Icon(Icons.check),
                label: const Text('Mark Completed'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => const SnoozeDialog(),
                  ).then((minutes) {
                    if (minutes != null) {
                      context
                          .read<RoutineProvider>()
                          .snoozeRoutine(routine.id, minutes);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Snoozed for $minutes minutes')),
                      );
                    }
                  });
                },
                icon: const Icon(Icons.snooze),
                label: const Text('Snooze'),
              ),
            ],
            if (status != RoutineStatus.pending)
              Container(
                padding: AppSpacing.paddingMd,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                        status == RoutineStatus.completed
                            ? Icons.check_circle
                            : Icons.error,
                        color: status == RoutineStatus.completed
                            ? AppColors.primary
                            : AppColors.error),
                    const SizedBox(width: 8),
                    Text('Already marked as ${status.name}'),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: Colors.grey)),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }

  IconData _getIconForType(RoutineType type) {
    switch (type) {
      case RoutineType.medicine:
        return Icons.medication;
      case RoutineType.supplement:
        return Icons.local_pharmacy;
      case RoutineType.custom:
        return Icons.fitness_center;
    }
  }
}

class SnoozeDialog extends StatelessWidget {
  const SnoozeDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Snooze Reminder'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _option(context, '15 Minutes', 15),
          _option(context, '30 Minutes', 30),
          _option(context, '1 Hour', 60),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  Widget _option(BuildContext context, String label, int minutes) {
    return ListTile(
      title: Text(label),
      onTap: () => Navigator.pop(context, minutes),
    );
  }
}
