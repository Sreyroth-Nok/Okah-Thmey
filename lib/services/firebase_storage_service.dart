import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'dart:typed_data';

/// Firebase Storage Service
/// Handles file uploads for resumes and profile images
class FirebaseStorageService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  
  // Storage bucket paths
  static const String _resumesPath = 'resumes';
  static const String _profilesPath = 'profiles';
  static const String _companiesPath = 'companies';

  /// Upload a resume file (mobile/desktop)
  /// Returns the download URL or null if failed
  static Future<String> uploadResume(File file, String userId) async {
    try {
      // Create unique filename
      String fileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      
      // Upload to Firebase Storage
      UploadTask task = _storage
          .ref()
          .child(_resumesPath)
          .child(fileName)
          .putFile(
            file,
            SettableMetadata(
              contentType: 'application/pdf',
              customMetadata: {'userId': userId},
            ),
          );
      
      // Wait for upload to complete
      TaskSnapshot snapshot = await task;
      
      // Get download URL
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print('Error uploading resume: $e');
      rethrow;
    }
  }

  /// Upload a resume file from bytes (web)
  /// Returns the download URL or null if failed
  static Future<String> uploadResumeBytes(Uint8List bytes, String fileName, String userId) async {
    try {
      // Create unique filename
      String uniqueFileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}_$fileName';
      
      // Upload to Firebase Storage
      UploadTask task = _storage
          .ref()
          .child(_resumesPath)
          .child(uniqueFileName)
          .putData(
            bytes,
            SettableMetadata(
              contentType: 'application/pdf',
              customMetadata: {'userId': userId},
            ),
          );
      
      // Wait for upload to complete
      TaskSnapshot snapshot = await task;
      
      // Get download URL
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print('Error uploading resume bytes: $e');
      rethrow;
    }
  }

  /// Upload a profile image
  /// Returns the download URL or null if failed
  static Future<String?> uploadProfileImage(File file, String userId) async {
    try {
      // Create unique filename
      String fileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      // Determine content type
      String contentType = 'image/jpeg';
      if (file.path.toLowerCase().endsWith('.png')) {
        contentType = 'image/png';
      } else if (file.path.toLowerCase().endsWith('.gif')) {
        contentType = 'image/gif';
      }
      
      // Upload to Firebase Storage
      UploadTask task = _storage
          .ref()
          .child(_profilesPath)
          .child(fileName)
          .putFile(
            file,
            SettableMetadata(contentType: contentType),
          );
      
      // Wait for upload to complete
      TaskSnapshot snapshot = await task;
      
      // Get download URL
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print('Error uploading profile image: $e');
      return null;
    }
  }

  /// Upload a company logo
  /// Returns the download URL or null if failed
  static Future<String?> uploadCompanyLogo(File file, String companyId) async {
    try {
      // Create unique filename
      String fileName = '${companyId}_logo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      // Upload to Firebase Storage
      UploadTask task = _storage
          .ref()
          .child(_companiesPath)
          .child(fileName)
          .putFile(
            file,
            SettableMetadata(contentType: 'image/jpeg'),
          );
      
      // Wait for upload to complete
      TaskSnapshot snapshot = await task;
      
      // Get download URL
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print('Error uploading company logo: $e');
      return null;
    }
  }

  /// Delete a file from storage
  static Future<bool> deleteFile(String downloadUrl) async {
    try {
      // Get reference from URL
      Reference ref = _storage.refFromURL(downloadUrl);
      await ref.delete();
      return true;
    } catch (e) {
      print('Error deleting file: $e');
      return false;
    }
  }

  /// Get file metadata
  static Future<Map<String, dynamic>?> getFileMetadata(String downloadUrl) async {
    try {
      Reference ref = _storage.refFromURL(downloadUrl);
      FullMetadata metadata = await ref.getMetadata();
      
      return {
        'name': metadata.name,
        'size': metadata.size,
        'contentType': metadata.contentType,
      };
    } catch (e) {
      print('Error getting file metadata: $e');
      return null;
    }
  }

  /// List all resumes for a user
  static Future<List<String>> listUserResumes(String userId) async {
    try {
      ListResult result = await _storage
          .ref()
          .child(_resumesPath)
          .list(const ListOptions(maxResults: 50));
      
      List<String> urls = [];
      for (Reference ref in result.items) {
        // Filter by userId in custom metadata
        FullMetadata? metadata = await ref.getMetadata();
        if (metadata?.customMetadata?['userId'] == userId) {
          String url = await ref.getDownloadURL();
          urls.add(url);
        }
      }
      
      return urls;
    } catch (e) {
      print('Error listing user resumes: $e');
      return [];
    }
  }

  /// Upload progress stream for tracking upload progress
  static Stream<TaskSnapshot> uploadResumeWithProgress(File file, String userId) {
    String fileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}.pdf';
    
    UploadTask task = _storage
        .ref()
        .child(_resumesPath)
        .child(fileName)
        .putFile(
          file,
          SettableMetadata(contentType: 'application/pdf'),
        );
    
    return task.snapshotEvents;
  }
}
