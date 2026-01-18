import 'package:flutter/material.dart';

enum RoutineType { medicine, supplement, custom }

class RoutineModel {
  final String id;
  final String groupId;
  final String title;
  final RoutineType type;
  final String assignedUserId;
  final String time; // HH:mm
  final int gracePeriodMinutes;
  final String? notes;
  final bool isActive;
  final DateTime createdAt;

  RoutineModel({
    required this.id,
    required this.groupId,
    required this.title,
    required this.type,
    required this.assignedUserId,
    required this.time,
    required this.gracePeriodMinutes,
    this.notes,
    required this.isActive,
    required this.createdAt,
  });

  TimeOfDay get timeOfDay {
    final parts = time.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groupId': groupId,
      'title': title,
      'type': type.name,
      'assignedUserId': assignedUserId,
      'time': time,
      'gracePeriodMinutes': gracePeriodMinutes,
      'notes': notes,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory RoutineModel.fromMap(Map<String, dynamic> map) {
    return RoutineModel(
      id: map['id'] ?? '',
      groupId: map['groupId'] ?? '',
      title: map['title'] ?? '',
      type: RoutineType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => RoutineType.custom,
      ),
      assignedUserId: map['assignedUserId'] ?? '',
      time: map['time'] ?? '09:00',
      gracePeriodMinutes: map['gracePeriodMinutes'] ?? 30,
      notes: map['notes'],
      isActive: map['isActive'] ?? true,
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}
