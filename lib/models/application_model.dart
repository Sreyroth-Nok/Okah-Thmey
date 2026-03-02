class Application {
  final String id;
  final String jobId;
  final String userId;
  final String resumeId;
  final String status;
  final DateTime appliedAt;

  Application({
    required this.id,
    required this.jobId,
    required this.userId,
    required this.resumeId,
    required this.status,
    required this.appliedAt,
  });

  factory Application.fromJson(Map<String, dynamic> json) {
    return Application(
      id: json['id']?.toString() ?? '',
      jobId: json['jobId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      resumeId: json['resumeId']?.toString() ?? '',
      status: json['status'] ?? 'pending',
      appliedAt: json['appliedAt'] is DateTime 
          ? json['appliedAt'] 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'jobId': jobId,
      'userId': userId,
      'resumeId': resumeId,
      'status': status,
      'appliedAt': appliedAt.toIso8601String(),
    };
  }
}
