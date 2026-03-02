import 'package:firebase_auth/firebase_auth.dart' as fa;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:okah_thmey/models/user_model.dart';

/// Firebase Authentication Service
/// Handles user registration, login, logout, and session management
class FirebaseAuthService {
  static final fa.FirebaseAuth _auth = fa.FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  
  static fa.User? _currentUser;
  static fa.User? get currentUser => _currentUser;
  
  /// Get current Firebase user
  static fa.User? get firebaseUser => _auth.currentUser;
  
  /// Stream of auth state changes
  static Stream<fa.User?> get authStateChanges => _auth.authStateChanges();

  /// Register a new user
  /// Returns the created user or null if failed
  static Future<fa.User?> register({
    required String email,
    required String password,
    required String name,
    required String role,
    String phone = '',
  }) async {
    try {
      // Create user with email and password
      fa.UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (result.user != null) {
        // Save user profile to Firestore
        await createUserDocument(
          uid: result.user!.uid,
          name: name,
          email: email,
          role: role,
          phone: phone,
        );
        
        _currentUser = result.user;
        return result.user;
      }
      
      return null;
    } on fa.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Login with email and password
  static Future<fa.User?> login({
    required String email,
    required String password,
  }) async {
    try {
      fa.UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (result.user != null) {
        _currentUser = result.user;
        // Fetch user data from Firestore (wrapped in try-catch to not block login)
        try {
          await getUserData(result.user!.uid);
        } catch (e) {
          // Log but don't fail login if user data fetch fails
          print('Warning: Could not fetch user data from Firestore: $e');
        }
      }
      
      return result.user;
    } on fa.FirebaseAuthException catch (e) {
      throw Exception(_handleAuthException(e));
    }
  }

  /// Login as guest (limited access)
  static Future<fa.User?> loginAsGuest() async {
    // For guest users, we create a pseudo-user
    // In production, you might want to handle this differently
    _currentUser = null;
    return null;
  }

  /// Logout current user
  static Future<void> logout() async {
    try {
      await _auth.signOut();
      _currentUser = null;
    } catch (e) {
      print('Logout error: $e');
    }
  }

  /// Create user document in Firestore
  static Future<void> createUserDocument({
    required String uid,
    required String name,
    required String email,
    required String role,
    String phone = '',
  }) async {
    try {
      await _db.collection('users').doc(uid).set({
        'name': name,
        'email': email,
        'role': role,
        'phone': phone,
        'profileImage': '',
        'createdAt': DateTime.now(),
        'updatedAt': DateTime.now(),
      });
    } catch (e) {
      print('Error creating user document: $e');
    }
  }

  /// Get user data from Firestore
  static Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }

  /// Update user profile
  static Future<bool> updateProfile({
    required String uid,
    String? name,
    String? phone,
    String? profileImage,
  }) async {
    try {
      Map<String, dynamic> updates = {
        'updatedAt': DateTime.now(),
      };
      
      if (name != null) updates['name'] = name;
      if (phone != null) updates['phone'] = phone;
      if (profileImage != null) updates['profileImage'] = profileImage;
      
      await _db.collection('users').doc(uid).update(updates);
      return true;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  /// Send password reset email
  static Future<bool> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return true;
    } on fa.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Check if user is logged in
  static bool isLoggedIn() {
    return _auth.currentUser != null;
  }

  /// Handle Firebase Auth exceptions and return user-friendly messages
  static String _handleAuthException(fa.FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'This email is already registered';
      case 'invalid-email':
        return 'Invalid email address';
      case 'weak-password':
        return 'Password is too weak';
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      default:
        return 'An error occurred. Please try again';
    }
  }
}
