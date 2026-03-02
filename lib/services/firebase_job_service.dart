import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:okah_thmey/models/job_model.dart';
import 'package:okah_thmey/models/company_model.dart';
import 'package:okah_thmey/models/category_model.dart';

/// Firebase Job Service
/// Handles all job-related operations with Cloud Firestore
class FirebaseJobService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  // Collection references
  static final CollectionReference _jobsCollection = _db.collection('jobs');
  static final CollectionReference _companiesCollection = _db.collection('companies');
  static final CollectionReference _categoriesCollection = _db.collection('categories');

  /// Get all active jobs
  static Future<List<Job>> getJobs() async {
    try {
      // Query without orderBy to avoid needing index
      QuerySnapshot snapshot = await _jobsCollection
          .where('status', isEqualTo: 'active')
          .get();
      
      // Map and sort locally
      List<Job> jobs = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return Job(
          id: data['id'] ?? 0,
          companyId: data['companyId'] ?? 0,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          salary: (data['salary'] ?? 0).toDouble(),
          location: data['location'] ?? '',
          categoryId: data['categoryId'] ?? 0,
          status: data['status'] ?? 'active',
          createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList();
      
      // Sort by createdAt locally (newest first)
      jobs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return jobs;
    } catch (e) {
      print('Error fetching jobs: $e');
      return [];
    }
  }

  /// Get jobs by category
  static Future<List<Job>> getJobsByCategory(int categoryId) async {
    try {
      // Query without orderBy to avoid needing index
      QuerySnapshot snapshot = await _jobsCollection
          .where('categoryId', isEqualTo: categoryId)
          .where('status', isEqualTo: 'active')
          .get();
      
      // Map and sort locally
      List<Job> jobs = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return Job(
          id: data['id'] ?? 0,
          companyId: data['companyId'] ?? 0,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          salary: (data['salary'] ?? 0).toDouble(),
          location: data['location'] ?? '',
          categoryId: data['categoryId'] ?? 0,
          status: data['status'] ?? 'active',
          createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList();
      
      // Sort by createdAt locally
      jobs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return jobs;
    } catch (e) {
      print('Error fetching jobs by category: $e');
      return [];
    }
  }

  /// Get job by ID
  static Future<Job?> getJobById(String jobId) async {
    try {
      DocumentSnapshot doc = await _jobsCollection.doc(jobId).get();
      
      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return Job(
          id: data['id'] ?? 0,
          companyId: data['companyId'] ?? 0,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          salary: (data['salary'] ?? 0).toDouble(),
          location: data['location'] ?? '',
          categoryId: data['categoryId'] ?? 0,
          status: data['status'] ?? 'active',
          createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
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
      // Query without orderBy to avoid needing index
      QuerySnapshot snapshot = await _jobsCollection
          .where('employerId', isEqualTo: employerId)
          .get();
      
      // Sort locally
      List<Job> jobs = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return Job(
          id: data['id'] ?? 0,
          companyId: data['companyId'] ?? 0,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          salary: (data['salary'] ?? 0).toDouble(),
          location: data['location'] ?? '',
          categoryId: data['categoryId'] ?? 0,
          status: data['status'] ?? 'active',
          createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList();
      
      // Sort by createdAt locally
      jobs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return jobs;
    } catch (e) {
      print('Error fetching employer jobs: $e');
      return [];
    }
  }

  /// Create a new job (employer only)
  static Future<String?> createJob({
    required String employerId,
    required String title,
    required String description,
    required double salary,
    required String location,
    required int categoryId,
    required int companyId,
    String? companyName,
  }) async {
    try {
      // Save company to companies collection
      if (companyName != null && companyName.isNotEmpty) {
        await _companiesCollection.doc(companyId.toString()).set({
          'id': companyId,
          'employerId': employerId,
          'name': companyName,
          'description': '',
          'location': location,
          'website': '',
          'createdAt': DateTime.now(),
        });
      }
      
      DocumentReference docRef = await _jobsCollection.add({
        'employerId': employerId,
        'title': title,
        'description': description,
        'salary': salary,
        'location': location,
        'categoryId': categoryId,
        'companyId': companyId,
        'companyName': companyName ?? '',
        'status': 'active',
        'createdAt': DateTime.now(),
        'updatedAt': DateTime.now(),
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
    double? salary,
    String? location,
    int? categoryId,
    String? status,
  }) async {
    try {
      Map<String, dynamic> updates = {
        'updatedAt': DateTime.now(),
      };
      
      if (title != null) updates['title'] = title;
      if (description != null) updates['description'] = description;
      if (salary != null) updates['salary'] = salary;
      if (location != null) updates['location'] = location;
      if (categoryId != null) updates['categoryId'] = categoryId;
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

  /// Search jobs by title or description
  static Future<List<Job>> searchJobs(String query) async {
    try {
      // Query without orderBy to avoid needing index
      QuerySnapshot snapshot = await _jobsCollection
          .where('status', isEqualTo: 'active')
          .get();
      
      // Map and filter locally
      List<Job> jobs = snapshot.docs
          .map((doc) {
            Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
            return Job(
              id: data['id'] ?? 0,
              companyId: data['companyId'] ?? 0,
              title: data['title'] ?? '',
              description: data['description'] ?? '',
              salary: (data['salary'] ?? 0).toDouble(),
              location: data['location'] ?? '',
              categoryId: data['categoryId'] ?? 0,
              status: data['status'] ?? 'active',
              createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
            );
          })
          .where((job) => 
              job.title.toLowerCase().contains(query.toLowerCase()) ||
              job.description.toLowerCase().contains(query.toLowerCase()) ||
              job.location.toLowerCase().contains(query.toLowerCase())
          )
          .toList();
      
      // Sort by createdAt locally
      jobs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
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
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return Company(
          id: data['id'] ?? 0,
          employerId: data['employerId'] ?? '',
          name: data['name'] ?? '',
          description: data['description'] ?? '',
          location: data['location'] ?? '',
          website: data['website'] ?? '',
        );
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
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return Company(
          id: data['id'] ?? 0,
          employerId: data['employerId'] ?? '',
          name: data['name'] ?? '',
          description: data['description'] ?? '',
          location: data['location'] ?? '',
          website: data['website'] ?? '',
        );
      }
      return null;
    } catch (e) {
      print('Error fetching company: $e');
      return null;
    }
  }

  // ==================== Categories ====================

  /// Get all categories
  static Future<List<Category>> getCategories() async {
    try {
      QuerySnapshot snapshot = await _categoriesCollection.get();
      
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return Category(
          id: data['id'] ?? 0,
          name: data['name'] ?? '',
        );
      }).toList();
    } catch (e) {
      print('Error fetching categories: $e');
      return [];
    }
  }

  /// Get category by ID
  static Future<Category?> getCategoryById(int categoryId) async {
    try {
      QuerySnapshot snapshot = await _categoriesCollection
          .where('id', isEqualTo: categoryId)
          .limit(1)
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        Map<String, dynamic> data = snapshot.docs.first.data() as Map<String, dynamic>;
        return Category(
          id: data['id'] ?? 0,
          name: data['name'] ?? '',
        );
      }
      return null;
    } catch (e) {
      print('Error fetching category: $e');
      return null;
    }
  }
}
