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
      // Query without orderBy to avoid needing index
      QuerySnapshot snapshot = await _applicationsCollection
          .where('userId', isEqualTo: userId)
          .get();
      
      // Map and sort locally
      List<Application> applications = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return Application(
          id: data['id'] ?? 0,
          jobId: data['jobId'] ?? 0,
          userId: data['userId'] ?? '',
          resumeId: data['resumeId'] ?? '',
          status: data['status'] ?? 'pending',
          appliedAt: (data['appliedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList();
      
      // Sort by appliedAt locally (newest first)
      applications.sort((a, b) => b.appliedAt.compareTo(a.appliedAt));
      return applications;
    } catch (e) {
      print('Error fetching applications: $e');
      return [];
    }
  }

  /// Get all applicants for a job
  static Future<List<Application>> getJobApplicants(String jobId) async {
    try {
      // Query without orderBy to avoid needing index
      QuerySnapshot snapshot = await _applicationsCollection
          .where('jobId', isEqualTo: jobId)
          .get();
      
      // Map and sort locally
      List<Application> applications = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return Application(
          id: data['id'] ?? 0,
          jobId: data['jobId'] ?? 0,
          userId: data['userId'] ?? '',
          resumeId: data['resumeId'] ?? '',
          status: data['status'] ?? 'pending',
          appliedAt: (data['appliedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList();
      
      // Sort by appliedAt locally (newest first)
      applications.sort((a, b) => b.appliedAt.compareTo(a.appliedAt));
      return applications;
    } catch (e) {
      print('Error fetching job applicants: $e');
      return [];
    }
  }

  /// Apply for a job
  static Future<String?> applyForJob({
    required String jobId,
    required String userId,
    required String resumeId,
    String? coverLetter,
  }) async {
    try {
      // Check if already applied
      QuerySnapshot existing = await _applicationsCollection
          .where('jobId', isEqualTo: jobId)
          .where('userId', isEqualTo: userId)
          .get();
      
      if (existing.docs.isNotEmpty) {
        return null; // Already applied
      }
      
      // Create new application
      DocumentReference docRef = await _applicationsCollection.add({
        'jobId': jobId,
        'userId': userId,
        'resumeId': resumeId,
        'coverLetter': coverLetter ?? '',
        'status': 'pending',
        'appliedAt': DateTime.now(),
        'updatedAt': DateTime.now(),
      });
      
      // Update application with its ID
      await docRef.update({'id': docRef.id});
      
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
          .where('jobId', isEqualTo: jobId)
          .where('userId', isEqualTo: userId)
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
  }) async {
    try {
      await _applicationsCollection.doc(applicationId).update({
        'status': status,
        'updatedAt': DateTime.now(),
      });
      return true;
    } catch (e) {
      print('Error updating application status: $e');
      return false;
    }
  }

  /// Withdraw application (for job seekers)
  static Future<bool> withdrawApplication(String applicationId) async {
    try {
      await _applicationsCollection.doc(applicationId).delete();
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
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return Application(
          id: data['id'] ?? 0,
          jobId: data['jobId'] ?? 0,
          userId: data['userId'] ?? '',
          resumeId: data['resumeId'] ?? '',
          status: data['status'] ?? 'pending',
          appliedAt: (data['appliedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }
      return null;
    } catch (e) {
      print('Error fetching application: $e');
      return null;
    }
  }

  /// Get count of applications by status
  static Future<Map<String, int>> getApplicationStats(String userId) async {
    try {
      QuerySnapshot allSnap = await _applicationsCollection
          .where('userId', isEqualTo: userId)
          .get();
      
      Map<String, int> stats = {
        'total': allSnap.size,
        'pending': 0,
        'accepted': 0,
        'rejected': 0,
      };
      
      for (var doc in allSnap.docs) {
        String status = (doc.data() as Map<String, dynamic>)['status'] ?? 'pending';
        stats[status] = (stats[status] ?? 0) + 1;
      }
      
      return stats;
    } catch (e) {
      print('Error getting stats: $e');
      return {'total': 0, 'pending': 0, 'accepted': 0, 'rejected': 0};
    }
  }
}
