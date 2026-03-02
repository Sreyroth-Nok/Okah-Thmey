import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:okah_thmey/models/application_model.dart';

/// Firebase Application Service
/// Handles job applications with Cloud Firestore
class FirebaseApplicationService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  static final CollectionReference _applicationsCollection = 
      _db.collection('applications');

  /// Get all applications for a user
  static Future<List<Application>> getUserApplications(String userId) async {
    try {
      QuerySnapshot snapshot = await _applicationsCollection
          .where('user_id', isEqualTo: userId)
          .orderBy('applied_at', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        return Application.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('Error fetching applications: $e');
      return [];
    }
  }

  /// Get all applicants for a job
  static Future<List<Application>> getJobApplicants(String jobId) async {
    try {
      QuerySnapshot snapshot = await _applicationsCollection
          .where('job_id', isEqualTo: jobId)
          .orderBy('applied_at', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        return Application.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('Error fetching job applicants: $e');
      return [];
    }
  }

  /// Get all applications for employer
  static Future<List<Application>> getEmployerApplications(String employerId) async {
    try {
      QuerySnapshot snapshot = await _applicationsCollection
          .where('employer_id', isEqualTo: employerId)
          .orderBy('applied_at', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        return Application.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('Error fetching employer applications: $e');
      return [];
    }
  }

  /// Apply for a job
  static Future<String?> applyForJob({
    required String jobId,
    required String jobTitle,
    required String companyName,
    required String employerId,
    required String userId,
    required String userName,
    required String userEmail,
    required String userPhone,
    required String resumeUrl,
    String? coverLetter,
  }) async {
    try {
      // Check if already applied
      QuerySnapshot existing = await _applicationsCollection
          .where('job_id', isEqualTo: jobId)
          .where('user_id', isEqualTo: userId)
          .get();
      
      if (existing.docs.isNotEmpty) {
        return null; // Already applied
      }

      final now = DateTime.now();
      
      // Create new application
      DocumentReference docRef = await _applicationsCollection.add({
        'job_id': jobId,
        'job_title': jobTitle,
        'company_name': companyName,
        'user_id': userId,
        'user_name': userName,
        'user_email': userEmail,
        'user_phone': userPhone,
        'resume_url': resumeUrl,
        'cover_letter': coverLetter ?? '',
        'status': 'pending',
        'employer_id': employerId,
        'applied_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      });
      
      return docRef.id;
    } catch (e) {
      print('Error applying for job: $e');
      return null;
    }
  }

  /// Check if user has applied for a job
  static Future<bool> hasApplied(String jobId, String userId) async {
    try {
      QuerySnapshot snapshot = await _applicationsCollection
          .where('job_id', isEqualTo: jobId)
          .where('user_id', isEqualTo: userId)
          .get();
      
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error checking application: $e');
      return false;
    }
  }

  /// Update application status (for employers)
  static Future<bool> updateApplicationStatus({
    required String applicationId,
    required String status,
    String? notes,
    DateTime? interviewDate,
  }) async {
    try {
      Map<String, dynamic> updates = {
        'status': status,
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      if (notes != null) updates['notes'] = notes;
      if (interviewDate != null) updates['interview_date'] = interviewDate.toIso8601String();
      
      await _applicationsCollection.doc(applicationId).update(updates);
      return true;
    } catch (e) {
      print('Error updating application status: $e');
      return false;
    }
  }

  /// Withdraw application (for job seekers)
  static Future<bool> withdrawApplication(String applicationId) async {
    try {
      await _applicationsCollection.doc(applicationId).update({
        'status': 'withdrawn',
        'updated_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      print('Error withdrawing application: $e');
      return false;
    }
  }

  /// Get application by ID
  static Future<Application?> getApplicationById(String applicationId) async {
    try {
      DocumentSnapshot doc = await _applicationsCollection.doc(applicationId).get();
      
      if (doc.exists) {
        return Application.fromFirestore(doc.id, doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error fetching application: $e');
      return null;
    }
  }

  /// Get application count by status
  static Future<Map<String, int>> getApplicationStats(String userId) async {
    try {
      QuerySnapshot allSnap = await _applicationsCollection
          .where('user_id', isEqualTo: userId)
          .get();
      
      Map<String, int> stats = {
        'total': allSnap.size,
        'pending': 0,
        'reviewing': 0,
        'shortlisted': 0,
        'interview': 0,
        'rejected': 0,
        'withdrawn': 0,
      };
      
      for (var doc in allSnap.docs) {
        String status = (doc.data() as Map<String, dynamic>)['status'] ?? 'pending';
        stats[status] = (stats[status] ?? 0) + 1;
      }
      
      return stats;
    } catch (e) {
      print('Error getting stats: $e');
      return {'total': 0, 'pending': 0, 'reviewing': 0, 'shortlisted': 0, 'interview': 0, 'rejected': 0, 'withdrawn': 0};
    }
  }
}
