class Incident {
  final String id;
  final String incidentNumber;
  final String reporterPhone;
  final String description;
  final String category;
  final String priority;
  final String status;
  final Map<String, dynamic> location;
  final List<String> mediaUrls;
  final String? guardianAssigned;
  final DateTime createdAt;
  final DateTime updatedAt;

  Incident({
    required this.id,
    required this.incidentNumber,
    required this.reporterPhone,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.location,
    required this.mediaUrls,
    this.guardianAssigned,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Incident.fromJson(Map<String, dynamic> json) {
    return Incident(
      id: json['_id'] ?? '',
      incidentNumber: json['incidentNumber'] ?? '',
      reporterPhone: json['reporterPhone'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      priority: json['priority'] ?? 'P2',
      status: json['status'] ?? 'reported',
      location: json['location'] ?? {},
      mediaUrls: List<String>.from(json['mediaUrls'] ?? []),
      guardianAssigned: json['guardianAssigned'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'incidentNumber': incidentNumber,
      'reporterPhone': reporterPhone,
      'description': description,
      'category': category,
      'priority': priority,
      'status': status,
      'location': location,
      'mediaUrls': mediaUrls,
      'guardianAssigned': guardianAssigned,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Helper methods
  double get latitude => location['coordinates']?[1] ?? 0.0;
  double get longitude => location['coordinates']?[0] ?? 0.0;

  String get formattedLocation {
    try {
      return '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
    } catch (e) {
      return 'Location not available';
    }
  }

  bool get isAllocated => guardianAssigned != null;
}