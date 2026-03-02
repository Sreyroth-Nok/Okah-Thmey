/// Category Model - Production Ready Firestore Schema
/// Collection: categories/{category_id}
class Category {
  // Document ID from Firestore (primary key)
  final String id;
  
  // Category Details
  final String name;
  final String nameKm;
  final String icon;
  final String slug;
  
  // Statistics
  final int jobCount;
  final bool isActive;
  final int sortOrder;
  
  // Timestamps
  final DateTime createdAt;

  Category({
    required this.id,
    required this.name,
    this.nameKm = '',
    this.icon = 'work',
    required this.slug,
    this.jobCount = 0,
    this.isActive = true,
    this.sortOrder = 0,
    required this.createdAt,
  });

  /// Create Category from Firestore document
  factory Category.fromFirestore(String id, Map<String, dynamic> data) {
    return Category(
      id: id,
      name: data['name'] ?? '',
      nameKm: data['name_km'] ?? '',
      icon: data['icon'] ?? 'work',
      slug: data['slug'] ?? '',
      jobCount: data['job_count'] ?? 0,
      isActive: data['is_active'] ?? true,
      sortOrder: data['sort_order'] ?? 0,
      createdAt: data['created_at'] != null 
          ? DateTime.parse(data['created_at']) 
          : DateTime.now(),
    );
  }

  /// Convert Category to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'name_km': nameKm,
      'icon': icon,
      'slug': slug,
      'job_count': jobCount,
      'is_active': isActive,
      'sort_order': sortOrder,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  String toString() => 'Category(id: $id, name: $name)';
}
