import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:okah_thmey/models/job_model.dart';
import 'package:okah_thmey/models/company_model.dart';
import 'package:okah_thmey/models/category_model.dart';

/// Firebase Job Service - Production Ready
/// Handles all job-related operations with Cloud Firestore
class FirebaseJobService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  // Collection references
  static final CollectionReference _jobsCollection = _db.collection('jobs');
  static final CollectionReference _companiesCollection = _db.collection('companies');
  static final CollectionReference _categoriesCollection = _db.collection('categories');

  /// Get all active jobs with pagination
  static Future<List<Job>> getJobs({
    int limit = 20,
    String? lastDocId,
    String? categoryId,
    String? workMode,
    String? jobType,
  }) async {
    try {
      // For simple queries, get all and filter locally
      // This avoids needing composite indexes
      QuerySnapshot snapshot = await _jobsCollection
          .limit(limit * 2) // Get more to filter
          .get();
      
      var jobs = snapshot.docs.map((doc) {
        return Job.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
      }).where((job) => job.status == 'active').toList();

      // Apply filters locally
      if (categoryId != null) {
        jobs = jobs.where((job) => job.categoryId == categoryId).toList();
      }
      if (workMode != null) {
        jobs = jobs.where((job) => job.workMode == workMode).toList();
      }
      if (jobType != null) {
        jobs = jobs.where((job) => job.jobType == jobType).toList();
      }
      
      // Sort by createdAt descending
      jobs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      // Apply limit
      return jobs.take(limit).toList();
    } catch (e) {
      print('Error fetching jobs: $e');
      return [];
    }
  }

  /// Get jobs by category
  static Future<List<Job>> getJobsByCategory(String categoryId) async {
    try {
      // Get all jobs and filter locally to avoid index requirement
      QuerySnapshot snapshot = await _jobsCollection.get();
      
      return snapshot.docs
          .map((doc) => Job.fromFirestore(doc.id, doc.data() as Map<String, dynamic>))
          .where((job) => job.categoryId == categoryId && job.status == 'active')
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      print('Error fetching jobs by category: $e');
      return [];
    }
  }

  /// Get job by ID (Firestore document ID)
  static Future<Job?> getJobById(String jobId) async {
    try {
      DocumentSnapshot doc = await _jobsCollection.doc(jobId).get();
      
      if (doc.exists) {
        return Job.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error fetching job: $e');
      return null;
    }
  }

  /// Get jobs by employer
  static Future<List<Job>> getJobsByEmployer(String employerId) async {
    try {
      // Get all and filter locally
      QuerySnapshot snapshot = await _jobsCollection.get();
      
      return snapshot.docs
          .map((doc) => Job.fromFirestore(doc.id, doc.data() as Map<String, dynamic>))
          .where((job) => job.employerId == employerId)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      print('Error fetching employer jobs: $e');
      return [];
    }
  }

  /// Create a new job
  static Future<String?> createJob({
    required String employerId,
    required String title,
    required String description,
    required List<String> requirements,
    required List<String> benefits,
    required double salaryMin,
    required double salaryMax,
    String salaryCurrency = 'USD',
    String salaryType = 'monthly',
    required String location,
    required String jobType,
    required String workMode,
    required String experienceLevel,
    required String categoryId,
    required String companyId,
    String? companyName,
    String? companyLogoUrl,
    int? expiresInDays,
  }) async {
    try {
      final now = DateTime.now();
      final expiresAt = expiresInDays != null 
          ? now.add(Duration(days: expiresInDays))
          : now.add(const Duration(days: 30));

      // Get company info
      Company? company;
      if (companyId.isNotEmpty) {
        company = await getCompanyById(companyId);
      }

      DocumentReference docRef = await _jobsCollection.add({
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
        'status': 'active',
        'application_count': 0,
        'view_count': 0,
        'is_featured': false,
        'is_urgent': false,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
        'expires_at': expiresAt.toIso8601String(),
        'company_name': companyName ?? company?.name ?? '',
        'company_logo_url': companyLogoUrl ?? company?.logoUrl ?? '',
      });
      
      return docRef.id;
    } catch (e) {
      print('Error creating job: $e');
      return null;
    }
  }

  /// Update a job
  static Future<bool> updateJob({
    required String jobId,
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
    String? status,
  }) async {
    try {
      Map<String, dynamic> updates = {
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      if (title != null) updates['title'] = title;
      if (description != null) updates['description'] = description;
      if (requirements != null) updates['requirements'] = requirements;
      if (benefits != null) updates['benefits'] = benefits;
      if (salaryMin != null) updates['salary_min'] = salaryMin;
      if (salaryMax != null) updates['salary_max'] = salaryMax;
      if (salaryCurrency != null) updates['salary_currency'] = salaryCurrency;
      if (salaryType != null) updates['salary_type'] = salaryType;
      if (location != null) updates['location'] = location;
      if (jobType != null) updates['job_type'] = jobType;
      if (workMode != null) updates['work_mode'] = workMode;
      if (experienceLevel != null) updates['experience_level'] = experienceLevel;
      if (categoryId != null) updates['category_id'] = categoryId;
      if (status != null) updates['status'] = status;
      
      await _jobsCollection.doc(jobId).update(updates);
      return true;
    } catch (e) {
      print('Error updating job: $e');
      return false;
    }
  }

  /// Delete a job
  static Future<bool> deleteJob(String jobId) async {
    try {
      await _jobsCollection.doc(jobId).delete();
      return true;
    } catch (e) {
      print('Error deleting job: $e');
      return false;
    }
  }

  /// Increment job view count
  static Future<void> incrementViewCount(String jobId) async {
    try {
      await _jobsCollection.doc(jobId).update({
        'view_count': FieldValue.increment(1),
      });
    } catch (e) {
      print('Error incrementing view count: $e');
    }
  }

  /// Increment job application count
  static Future<void> incrementApplicationCount(String jobId) async {
    try {
      await _jobsCollection.doc(jobId).update({
        'application_count': FieldValue.increment(1),
      });
    } catch (e) {
      print('Error incrementing application count: $e');
    }
  }

  /// Search jobs by title or description
  static Future<List<Job>> searchJobs(String query) async {
    try {
      // Get all active jobs and filter locally
      QuerySnapshot snapshot = await _jobsCollection.get();
      
      final jobs = snapshot.docs
          .map((doc) => Job.fromFirestore(doc.id, doc.data() as Map<String, dynamic>))
          .where((job) => job.status == 'active')
          .where((job) {
        final titleLower = job.title.toLowerCase();
        final descLower = job.description.toLowerCase();
        final queryLower = query.toLowerCase();
        return titleLower.contains(queryLower) || 
               descLower.contains(queryLower) ||
               job.location.toLowerCase().contains(queryLower);
      }).toList();
      
      // Sort by relevance (title matches first)
      jobs.sort((a, b) {
        final aTitle = a.title.toLowerCase().contains(query.toLowerCase());
        final bTitle = b.title.toLowerCase().contains(query.toLowerCase());
        if (aTitle && !bTitle) return -1;
        if (!aTitle && bTitle) return 1;
        return b.createdAt.compareTo(a.createdAt);
      });
      
      return jobs;
    } catch (e) {
      print('Error searching jobs: $e');
      return [];
    }
  }

  // ==================== Companies ====================

  /// Get all companies
  static Future<List<Company>> getCompanies() async {
    try {
      QuerySnapshot snapshot = await _companiesCollection.get();
      
      return snapshot.docs.map((doc) {
        return Company.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('Error fetching companies: $e');
      return [];
    }
  }

  /// Get company by ID
  static Future<Company?> getCompanyById(String companyId) async {
    try {
      DocumentSnapshot doc = await _companiesCollection.doc(companyId).get();
      
      if (doc.exists) {
        return Company.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error fetching company: $e');
      return null;
    }
  }

  /// Get companies by employer
  static Future<List<Company>> getCompaniesByEmployer(String employerId) async {
    try {
      QuerySnapshot snapshot = await _companiesCollection
          .where('employer_id', isEqualTo: employerId)
          .get();
      
      return snapshot.docs.map((doc) {
        return Company.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('Error fetching employer companies: $e');
      return [];
    }
  }

  /// Create a company
  static Future<String?> createCompany({
    required String employerId,
    required String name,
    String description = '',
    String industry = '',
    String companySize = '',
    String location = '',
    String website = '',
    String? logoUrl,
    String? coverImageUrl,
    int? foundedYear,
  }) async {
    try {
      final now = DateTime.now();
      
      DocumentReference docRef = await _companiesCollection.add({
        'name': name,
        'description': description,
        'industry': industry,
        'company_size': companySize,
        'location': location,
        'website': website,
        'logo_url': logoUrl ?? '',
        'cover_image_url': coverImageUrl ?? '',
        'employer_id': employerId,
        'founded_year': foundedYear,
        'is_verified': false,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      });
      
      return docRef.id;
    } catch (e) {
      print('Error creating company: $e');
      return null;
    }
  }

  /// Update a company
  static Future<bool> updateCompany({
    required String companyId,
    String? name,
    String? description,
    String? industry,
    String? companySize,
    String? location,
    String? website,
    String? logoUrl,
    String? coverImageUrl,
  }) async {
    try {
      Map<String, dynamic> updates = {
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      if (name != null) updates['name'] = name;
      if (description != null) updates['description'] = description;
      if (industry != null) updates['industry'] = industry;
      if (companySize != null) updates['company_size'] = companySize;
      if (location != null) updates['location'] = location;
      if (website != null) updates['website'] = website;
      if (logoUrl != null) updates['logo_url'] = logoUrl;
      if (coverImageUrl != null) updates['cover_image_url'] = coverImageUrl;
      
      await _companiesCollection.doc(companyId).update(updates);
      return true;
    } catch (e) {
      print('Error updating company: $e');
      return false;
    }
  }

  // ==================== Categories ====================

  /// Get all categories
  static Future<List<Category>> getCategories() async {
    try {
      QuerySnapshot snapshot = await _categoriesCollection
          .orderBy('sort_order')
          .get();
      
      return snapshot.docs.map((doc) {
        return Category.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('Error fetching categories: $e');
      return [];
    }
  }

  /// Get category by ID
  static Future<Category?> getCategoryById(String categoryId) async {
    try {
      DocumentSnapshot doc = await _categoriesCollection.doc(categoryId).get();
      
      if (doc.exists) {
        return Category.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error fetching category: $e');
      return null;
    }
  }

  /// Get featured/urgent jobs
  static Future<List<Job>> getFeaturedJobs({int limit = 5}) async {
    try {
      // Get all and filter locally
      QuerySnapshot snapshot = await _jobsCollection.get();
      
      return snapshot.docs
          .map((doc) => Job.fromFirestore(doc.id, doc.data() as Map<String, dynamic>))
          .where((job) => job.status == 'active' && job.isFeatured)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt))
        ..take(limit);
    } catch (e) {
      print('Error fetching featured jobs: $e');
      return [];
    }
  }

  /// Get recent jobs
  static Future<List<Job>> getRecentJobs({int limit = 10}) async {
    try {
      QuerySnapshot snapshot = await _jobsCollection.get();
      
      final jobs = snapshot.docs
          .map((doc) => Job.fromFirestore(doc.id, doc.data() as Map<String, dynamic>))
          .where((job) => job.status == 'active')
          .toList();
      
      // Sort by createdAt descending
      jobs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      return jobs.take(limit).toList();
    } catch (e) {
      print('Error fetching recent jobs: $e');
      return [];
    }
  }
}
