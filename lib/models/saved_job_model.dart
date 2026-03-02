class SavedJob {
  final String id;
  final String userId;
  final String jobId;

  SavedJob({
    required this.id,
    required this.userId,
    required this.jobId,
  });

  factory SavedJob.fromJson(Map<String, dynamic> json) {
    return SavedJob(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      jobId: json['jobId']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'jobId': jobId,
    };
  }
}
