enum RoutineStatus { pending, completed, missed }

class RoutineLogModel {
  final String id;
  final String routineId;
  final String groupId;
  final String userId;
  final String date; // yyyy-MM-dd
  final RoutineStatus status;
  final DateTime timestamp;
  final String? imageUrl;

  RoutineLogModel({
    required this.id,
    required this.routineId,
    required this.groupId,
    required this.userId,
    required this.date,
    required this.status,
    required this.timestamp,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'routineId': routineId,
      'groupId': groupId,
      'userId': userId,
      'date': date,
      'status': status.name,
      'timestamp': timestamp.toIso8601String(),
      'imageUrl': imageUrl,
    };
  }

  factory RoutineLogModel.fromMap(Map<String, dynamic> map) {
    return RoutineLogModel(
      id: map['id'] ?? '',
      routineId: map['routineId'] ?? '',
      groupId: map['groupId'] ?? '',
      userId: map['userId'] ?? '',
      date: map['date'] ?? '',
      status: RoutineStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => RoutineStatus.pending,
      ),
      timestamp: DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(),
      imageUrl: map['imageUrl'],
    );
  }
}
