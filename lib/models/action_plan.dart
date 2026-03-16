class ActionPlan {
  final String id;
  final String reportId;
  final String description;
  final String status;
  final String createdAt;

  ActionPlan({
    required this.id,
    required this.reportId,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  factory ActionPlan.fromJson(Map<String, dynamic> json) {
    return ActionPlan(
      id: json['id'] ?? '',
      reportId: json['reportId'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      createdAt: json['createdAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reportId': reportId,
      'description': description,
      'status': status,
      'createdAt': createdAt,
    };
  }
}