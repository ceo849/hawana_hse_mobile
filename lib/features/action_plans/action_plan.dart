class ActionPlan {
  final String id;
  final String safetyReportId;
  final String title;
  final String description;
  final DateTime? dueDate;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ActionPlan({
    required this.id,
    required this.safetyReportId,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory ActionPlan.fromJson(Map<String, dynamic> json) {
    return ActionPlan(
      id: json['id'] ?? '',
      safetyReportId: json['safetyReportId'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      dueDate: json['dueDate'] != null
          ? DateTime.tryParse(json['dueDate'])
          : null,
      status: json['status'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'safetyReportId': safetyReportId,
      'title': title,
      'description': description,
      'dueDate': dueDate?.toIso8601String(),
      'status': status,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}