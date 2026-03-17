class ActionPlan {
  final String id;
  final String safetyReportId;
  final String title;
  final String description;
  final String dueDate;
  final String status;

  const ActionPlan({
    required this.id,
    required this.safetyReportId,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.status,
  });

  factory ActionPlan.fromJson(Map<String, dynamic> json) {
    return ActionPlan(
      id: json['id'] ?? '',
      safetyReportId: json['safetyReportId'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      dueDate: json['dueDate'] ?? '',
      status: json['status'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'safetyReportId': safetyReportId,
      'title': title,
      'description': description,
      'dueDate': dueDate,
      'status': status,
    };
  }
}