/// Company Model - Production Ready Firestore Schema
/// Collection: companies/{company_id}
class Company {
  // Document ID from Firestore (primary key)
  final String id;
  
  // Company Details
  final String name;
  final String description;
  final String industry;
  final String companySize;
  final String location;
  final String website;
  final String logoUrl;
  final String coverImageUrl;
  
  // Employer Reference
  final String employerId;
  
  // Additional Info
  final int? foundedYear;
  final bool isVerified;
  
  // Timestamps
  final DateTime createdAt;
  final DateTime updatedAt;

  Company({
    required this.id,
    required this.name,
    this.description = '',
    this.industry = '',
    this.companySize = '',
    this.location = '',
    this.website = '',
    this.logoUrl = '',
    this.coverImageUrl = '',
    required this.employerId,
    this.foundedYear,
    this.isVerified = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create Company from Firestore document
  factory Company.fromFirestore(String id, Map<String, dynamic> data) {
    return Company(
      id: id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      industry: data['industry'] ?? '',
      companySize: data['company_size'] ?? '',
      location: data['location'] ?? '',
      website: data['website'] ?? '',
      logoUrl: data['logo_url'] ?? '',
      coverImageUrl: data['cover_image_url'] ?? '',
      employerId: data['employer_id'] ?? '',
      foundedYear: data['founded_year'],
      isVerified: data['is_verified'] ?? false,
      createdAt: data['created_at'] != null 
          ? DateTime.parse(data['created_at']) 
          : DateTime.now(),
      updatedAt: data['updated_at'] != null 
          ? DateTime.parse(data['updated_at']) 
          : DateTime.now(),
    );
  }

  /// Convert Company to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'industry': industry,
      'company_size': companySize,
      'location': location,
      'website': website,
      'logo_url': logoUrl,
      'cover_image_url': coverImageUrl,
      'employer_id': employerId,
      'founded_year': foundedYear,
      'is_verified': isVerified,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  Company copyWith({
    String? id,
    String? name,
    String? description,
    String? industry,
    String? companySize,
    String? location,
    String? website,
    String? logoUrl,
    String? coverImageUrl,
    String? employerId,
    int? foundedYear,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Company(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      industry: industry ?? this.industry,
      companySize: companySize ?? this.companySize,
      location: location ?? this.location,
      website: website ?? this.website,
      logoUrl: logoUrl ?? this.logoUrl,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      employerId: employerId ?? this.employerId,
      foundedYear: foundedYear ?? this.foundedYear,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Get company size label
  String get companySizeLabel {
    switch (companySize) {
      case '1-10': return '1-10 employees';
      case '11-50': return '11-50 employees';
      case '51-200': return '51-200 employees';
      case '201-500': return '201-500 employees';
      case '501-1000': return '501-1000 employees';
      case '1000+': return '1000+ employees';
      default: return companySize;
    }
  }

  @override
  String toString() => 'Company(id: $id, name: $name)';
}
