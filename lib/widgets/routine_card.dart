import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/routine_model.dart';
import '../models/log_model.dart';
import '../theme.dart';

class RoutineCard extends StatelessWidget {
  final RoutineModel routine;
  final RoutineStatus status;
  final VoidCallback onTap;

  const RoutineCard({
    super.key,
    required this.routine,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat.jm();
    final dt =
        DateTime(2024, 1, 1, routine.timeOfDay.hour, routine.timeOfDay.minute);

    Color statusColor;
    IconData statusIcon;

    switch (status) {
      case RoutineStatus.completed:
        statusColor = AppColors.primary;
        statusIcon = Icons.check_circle;
        break;
      case RoutineStatus.missed:
        statusColor = AppColors.error;
        statusIcon = Icons.cancel;
        break;
      case RoutineStatus.pending:
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.access_time;
        break;
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.paddingMd,
          child: Row(
            children: [
              Container(
                padding: AppSpacing.paddingSm,
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(statusIcon, color: statusColor, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      routine.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeFormat.format(dt),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
              if (routine.assignedUserId.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Assigned', // In real app, show user name
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.onSecondaryContainer,
                        ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
