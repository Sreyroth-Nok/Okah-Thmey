/// Job Model - Production Ready Firestore Schema
/// Collection: jobs/{job_id}
class Job {
  // Document ID from Firestore (primary key)
  final String id;
  
  // Job Details
  final String title;
  final String description;
  final List<String> requirements;
  final List<String> benefits;
  
  // Salary Information
  final double salaryMin;
  final double salaryMax;
  final String salaryCurrency;
  final String salaryType; // 'hourly' | 'monthly' | 'yearly'
  
  // Location & Type
  final String location;
  final String jobType; // 'full_time' | 'part_time' | 'contract' | 'internship'
  final String workMode; // 'onsite' | 'remote' | 'hybrid'
  final String experienceLevel; // 'entry' | 'mid' | 'senior' | 'lead'
  
  // References
  final String categoryId;
  final String companyId;
  final String employerId;
  
  // Status & Tracking
  final String status; // 'active' | 'closed' | 'draft'
  final int applicationCount;
  final int viewCount;
  final bool isFeatured;
  final bool isUrgent;
  
  // Timestamps
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? expiresAt;
  
  // Company Info (denormalized for read performance)
  final String? companyName;
  final String? companyLogoUrl;

  Job({
    required this.id,
    required this.title,
    required this.description,
    this.requirements = const [],
    this.benefits = const [],
    this.salaryMin = 0,
    this.salaryMax = 0,
    this.salaryCurrency = 'USD',
    this.salaryType = 'monthly',
    required this.location,
    this.jobType = 'full_time',
    this.workMode = 'onsite',
    this.experienceLevel = 'mid',
    required this.categoryId,
    required this.companyId,
    required this.employerId,
    this.status = 'active',
    this.applicationCount = 0,
    this.viewCount = 0,
    this.isFeatured = false,
    this.isUrgent = false,
    required this.createdAt,
    required this.updatedAt,
    this.expiresAt,
    this.companyName,
    this.companyLogoUrl,
  });

  /// Create Job from Firestore document
  factory Job.fromFirestore(String id, Map<String, dynamic> data) {
    return Job(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      requirements: List<String>.from(data['requirements'] ?? []),
      benefits: List<String>.from(data['benefits'] ?? []),
      salaryMin: (data['salary_min'] ?? 0).toDouble(),
      salaryMax: (data['salary_max'] ?? 0).toDouble(),
      salaryCurrency: data['salary_currency'] ?? 'USD',
      salaryType: data['salary_type'] ?? 'monthly',
      location: data['location'] ?? '',
      jobType: data['job_type'] ?? 'full_time',
      workMode: data['work_mode'] ?? 'onsite',
      experienceLevel: data['experience_level'] ?? 'mid',
      categoryId: data['category_id'] ?? '',
      companyId: data['company_id'] ?? '',
      employerId: data['employer_id'] ?? '',
      status: data['status'] ?? 'active',
      applicationCount: data['application_count'] ?? 0,
      viewCount: data['view_count'] ?? 0,
      isFeatured: data['is_featured'] ?? false,
      isUrgent: data['is_urgent'] ?? false,
      createdAt: data['created_at'] != null 
          ? DateTime.parse(data['created_at']) 
          : DateTime.now(),
      updatedAt: data['updated_at'] != null 
          ? DateTime.parse(data['updated_at']) 
          : DateTime.now(),
      expiresAt: data['expires_at'] != null 
          ? DateTime.parse(data['expires_at']) 
          : null,
      companyName: data['company_name'],
      companyLogoUrl: data['company_logo_url'],
    );
  }

  /// Convert Job to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'requirements': requirements,
      'benefits': benefits,
      'salary_min': salaryMin,
      'salary_max': salaryMax,
      'salary_currency': salaryCurrency,
      'salary_type': salaryType,
      'location': location,
      'job_type': jobType,
      'work_mode': workMode,
      'experience_level': experienceLevel,
      'category_id': categoryId,
      'company_id': companyId,
      'employer_id': employerId,
      'status': status,
      'application_count': applicationCount,
      'view_count': viewCount,
      'is_featured': isFeatured,
      'is_urgent': isUrgent,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'expires_at': expiresAt?.toIso8601String(),
      'company_name': companyName,
      'company_logo_url': companyLogoUrl,
    };
  }

  /// Create a copy with updated fields
  Job copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? requirements,
    List<String>? benefits,
    double? salaryMin,
    double? salaryMax,
    String? salaryCurrency,
    String? salaryType,
    String? location,
    String? jobType,
    String? workMode,
    String? experienceLevel,
    String? categoryId,
    String? companyId,
    String? employerId,
    String? status,
    int? applicationCount,
    int? viewCount,
    bool? isFeatured,
    bool? isUrgent,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? expiresAt,
    String? companyName,
    String? companyLogoUrl,
  }) {
    return Job(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      requirements: requirements ?? this.requirements,
      benefits: benefits ?? this.benefits,
      salaryMin: salaryMin ?? this.salaryMin,
      salaryMax: salaryMax ?? this.salaryMax,
      salaryCurrency: salaryCurrency ?? this.salaryCurrency,
      salaryType: salaryType ?? this.salaryType,
      location: location ?? this.location,
      jobType: jobType ?? this.jobType,
      workMode: workMode ?? this.workMode,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      categoryId: categoryId ?? this.categoryId,
      companyId: companyId ?? this.companyId,
      employerId: employerId ?? this.employerId,
      status: status ?? this.status,
      applicationCount: applicationCount ?? this.applicationCount,
      viewCount: viewCount ?? this.viewCount,
      isFeatured: isFeatured ?? this.isFeatured,
      isUrgent: isUrgent ?? this.isUrgent,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      companyName: companyName ?? this.companyName,
      companyLogoUrl: companyLogoUrl ?? this.companyLogoUrl,
    );
  }

  /// Get formatted salary range
  String get salaryRange {
    if (salaryMin == 0 && salaryMax == 0) return 'Negotiable';
    return '\$${salaryMin.toStringAsFixed(0)} - \$${salaryMax.toStringAsFixed(0)} $salaryCurrency/$salaryType';
  }

  /// Get job type label
  String get jobTypeLabel {
    switch (jobType) {
      case 'full_time': return 'Full-time';
      case 'part_time': return 'Part-time';
      case 'contract': return 'Contract';
      case 'internship': return 'Internship';
      default: return jobType;
    }
  }

  /// Get work mode label
  String get workModeLabel {
    switch (workMode) {
      case 'onsite': return 'On-site';
      case 'remote': return 'Remote';
      case 'hybrid': return 'Hybrid';
      default: return workMode;
    }
  }

  /// Check if job is expired
  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  @override
  String toString() => 'Job(id: $id, title: $title)';
}
