class UserModel {
  final String uid;
  final String name;
  final String email;
  final String timezone;
  final String? photoUrl;
  final List<String> groupIds;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.timezone,
    this.photoUrl,
    required this.groupIds,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'timezone': timezone,
      'photoUrl': photoUrl,
      'groupIds': groupIds,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      timezone: map['timezone'] ?? '',
      photoUrl: map['photoUrl'],
      groupIds: List<String>.from(map['groupIds'] ?? []),
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? timezone,
    String? photoUrl,
    List<String>? groupIds,
    DateTime? createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      timezone: timezone ?? this.timezone,
      photoUrl: photoUrl ?? this.photoUrl,
      groupIds: groupIds ?? this.groupIds,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
