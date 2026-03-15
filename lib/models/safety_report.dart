class SafetyReport {
  final String id;
  final String description;
  final String status;

  const SafetyReport({
    required this.id,
    required this.description,
    required this.status,
  });

  factory SafetyReport.fromJson(Map<String, dynamic> json) {
    return SafetyReport(
      id: json['id'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'status': status,
    };
  }
}