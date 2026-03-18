class SafetyReport {
  final String id;
  final String title;
  final String description;
  final String status;

  const SafetyReport({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
  });

  factory SafetyReport.fromJson(Map<String, dynamic> json) {
    return SafetyReport(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status,
    };
  }
}