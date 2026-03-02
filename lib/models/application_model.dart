/// Application Model - Production Ready Firestore Schema
/// Collection: applications/{application_id}
class Application {
  // Document ID from Firestore (primary key)
  final String id;
  
  // Job References
  final String jobId;
  final String jobTitle;
  final String companyName;
  
  // User References
  final String userId;
  final String userName;
  final String userEmail;
  final String userPhone;
  
  // Application Details
  final String resumeUrl;
  final String coverLetter;
  
  // Status
  final String status; // 'pending' | 'reviewing' | 'shortlisted' | 'interview' | 'rejected' | 'withdrawn'
  
  // Employer Reference
  final String employerId;
  
  // Additional Info
  final String? notes;
  final DateTime? interviewDate;
  
  // Timestamps
  final DateTime appliedAt;
  final DateTime updatedAt;

  Application({
    required this.id,
    required this.jobId,
    required this.jobTitle,
    required this.companyName,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userPhone,
    required this.resumeUrl,
    this.coverLetter = '',
    this.status = 'pending',
    required this.employerId,
    this.notes,
    this.interviewDate,
    required this.appliedAt,
    required this.updatedAt,
  });

  /// Create Application from Firestore document
  factory Application.fromFirestore(String id, Map<String, dynamic> data) {
    return Application(
      id: id,
      jobId: data['job_id'] ?? '',
      jobTitle: data['job_title'] ?? '',
      companyName: data['company_name'] ?? '',
      userId: data['user_id'] ?? '',
      userName: data['user_name'] ?? '',
      userEmail: data['user_email'] ?? '',
      userPhone: data['user_phone'] ?? '',
      resumeUrl: data['resume_url'] ?? '',
      coverLetter: data['cover_letter'] ?? '',
      status: data['status'] ?? 'pending',
      employerId: data['employer_id'] ?? '',
      notes: data['notes'],
      interviewDate: data['interview_date'] != null 
          ? DateTime.parse(data['interview_date']) 
          : null,
      appliedAt: data['applied_at'] != null 
          ? DateTime.parse(data['applied_at']) 
          : DateTime.now(),
      updatedAt: data['updated_at'] != null 
          ? DateTime.parse(data['updated_at']) 
          : DateTime.now(),
    );
  }

  /// Convert Application to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'job_id': jobId,
      'job_title': jobTitle,
      'company_name': companyName,
      'user_id': userId,
      'user_name': userName,
      'user_email': userEmail,
      'user_phone': userPhone,
      'resume_url': resumeUrl,
      'cover_letter': coverLetter,
      'status': status,
      'employer_id': employerId,
      'notes': notes,
      'interview_date': interviewDate?.toIso8601String(),
      'applied_at': appliedAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  Application copyWith({
    String? id,
    String? jobId,
    String? jobTitle,
    String? companyName,
    String? userId,
    String? userName,
    String? userEmail,
    String? userPhone,
    String? resumeUrl,
    String? coverLetter,
    String? status,
    String? employerId,
    String? notes,
    DateTime? interviewDate,
    DateTime? appliedAt,
    DateTime? updatedAt,
  }) {
    return Application(
      id: id ?? this.id,
      jobId: jobId ?? this.jobId,
      jobTitle: jobTitle ?? this.jobTitle,
      companyName: companyName ?? this.companyName,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userPhone: userPhone ?? this.userPhone,
      resumeUrl: resumeUrl ?? this.resumeUrl,
      coverLetter: coverLetter ?? this.coverLetter,
      status: status ?? this.status,
      employerId: employerId ?? this.employerId,
      notes: notes ?? this.notes,
      interviewDate: interviewDate ?? this.interviewDate,
      appliedAt: appliedAt ?? this.appliedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Get status label
  String get statusLabel {
    switch (status) {
      case 'pending': return 'Pending Review';
      case 'reviewing': return 'Under Review';
      case 'shortlisted': return 'Shortlisted';
      case 'interview': return 'Interview Scheduled';
      case 'rejected': return 'Not Selected';
      case 'withdrawn': return 'Withdrawn';
      default: return status;
    }
  }

  /// Check if application is active
  bool get isActive {
    return status != 'rejected' && status != 'withdrawn';
  }

  @override
  String toString() => 'Application(id: $id, jobId: $jobId, status: $status)';
}
