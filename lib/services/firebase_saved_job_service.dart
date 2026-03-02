import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:okah_thmey/models/saved_job_model.dart';

/// Firebase Saved Job Service
/// Handles saved jobs with Cloud Firestore
class FirebaseSavedJobService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  static final CollectionReference _savedJobsCollection = 
      _db.collection('saved_jobs');

  /// Get all saved jobs for a user
  static Future<List<SavedJob>> getSavedJobs(String userId) async {
    try {
      QuerySnapshot snapshot = await _savedJobsCollection
          .where('userId', isEqualTo: userId)
          .get();
      
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return SavedJob(
          id: data['id'] ?? '',
          userId: data['userId'] ?? '',
          jobId: data['jobId'] ?? '',
        );
      }).toList();
    } catch (e) {
      print('Error fetching saved jobs: $e');
      return [];
    }
  }

  /// Check if a job is saved by a user
  static Future<bool> isJobSaved(String jobId, String userId) async {
    try {
      QuerySnapshot snapshot = await _savedJobsCollection
          .where('jobId', isEqualTo: jobId)
          .where('userId', isEqualTo: userId)
          .get();
      
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error checking saved job: $e');
      return false;
    }
  }

  /// Save a job for a user
  static Future<bool> saveJob(String jobId, String userId) async {
    try {
      // Check if already saved
      final alreadySaved = await isJobSaved(jobId, userId);
      if (alreadySaved) {
        return false;
      }

      DocumentReference docRef = await _savedJobsCollection.add({
        'userId': userId,
        'jobId': jobId,
        'savedAt': DateTime.now(),
      });

      // Update with ID
      await docRef.update({'id': docRef.id});
      return true;
    } catch (e) {
      print('Error saving job: $e');
      return false;
    }
  }

  /// Unsave a job
  static Future<bool> unsaveJob(String jobId, String userId) async {
    try {
      QuerySnapshot snapshot = await _savedJobsCollection
          .where('jobId', isEqualTo: jobId)
          .where('userId', isEqualTo: userId)
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        await snapshot.docs.first.reference.delete();
        return true;
      }
      return false;
    } catch (e) {
      print('Error unsaving job: $e');
      return false;
    }
  }

  /// Toggle save status
  static Future<bool> toggleSaveJob(String jobId, String userId) async {
    final isSaved = await isJobSaved(jobId, userId);
    if (isSaved) {
      return await unsaveJob(jobId, userId);
    } else {
      return await saveJob(jobId, userId);
    }
  }
}
