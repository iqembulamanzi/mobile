class Team {
  final String id;
  final String name;
  final String description;
  final String? leaderId;
  final List<String> memberIds;
  final List<String> specializations;
  final bool active;
  final Map<String, dynamic>? performance;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Team({
    required this.id,
    required this.name,
    required this.description,
    this.leaderId,
    required this.memberIds,
    required this.specializations,
    required this.active,
    this.performance,
    this.createdAt,
    this.updatedAt,
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      leaderId: json['leaderId'],
      memberIds: List<String>.from(json['memberIds'] ?? []),
      specializations: List<String>.from(json['specializations'] ?? []),
      active: json['active'] ?? true,
      performance: json['performance'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'description': description,
      'leaderId': leaderId,
      'memberIds': memberIds,
      'specializations': specializations,
      'active': active,
      'performance': performance,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // Computed properties
  int get memberCount => memberIds.length;

  double get performanceScore => performance?['score'] ?? 0.0;

  String get statusText => active ? 'Active' : 'Inactive';

  // Helper methods
  bool hasSpecialization(String specialization) {
    return specializations.contains(specialization);
  }

  bool containsMember(String userId) {
    return memberIds.contains(userId);
  }
}