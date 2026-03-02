import 'package:okah_thmey/models/user_model.dart';

class AuthService {
  static User? _currentUser;

  static User? get currentUser => _currentUser;

  static Future<bool> login(String email, String password) async {
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));
    
    // For demo purposes, we'll create a mock user
    // If email contains 'employer', set role to employer for testing
    final role = email.contains('employer') ? 'employer' : 'job_seeker';
    
    _currentUser = User(
      id: 1,
      name: role == 'employer' ? 'Tech Solutions' : 'John Doe',
      email: email,
      password: password,
      role: role,
      phone: '1234567890',
      profileImage: '',
      headline: role == 'employer' ? 'Leading Tech Innovators' : 'Senior Software Engineer',
      location: role == 'employer' ? 'Phnom Penh, Cambodia' : 'San Francisco, CA',
    );
    
    return true;
  }

  static Future<bool> loginAsGuest() async {
    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Create a mock guest user
    _currentUser = User(
      id: 0,
      name: 'Guest User',
      email: 'guest@okah.com',
      password: '',
      role: 'guest',
      phone: '',
      profileImage: '',
    );
    
    return true;
  }

  static Future<bool> signup(String name, String email, String password, String role, String phone) async {
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));
    
    // For demo purposes, we'll create a new user
    _currentUser = User(
      id: 2,
      name: name,
      email: email,
      password: password,
      role: role,
      phone: phone,
      profileImage: '',
      headline: role == 'employer' ? 'Company Recruitment' : 'Job Seeker',
      location: 'Phnom Penh, Cambodia',
    );
    
    return true;
  }

  static Future<void> updateCurrentUser({
    String? name,
    String? headline,
    String? location,
    String? phone,
  }) async {
    if (_currentUser == null) return;
    
    _currentUser = User(
      id: _currentUser!.id,
      name: name ?? _currentUser!.name,
      email: _currentUser!.email,
      password: _currentUser!.password,
      role: _currentUser!.role,
      phone: phone ?? _currentUser!.phone,
      profileImage: _currentUser!.profileImage,
      headline: headline ?? _currentUser!.headline,
      location: location ?? _currentUser!.location,
    );
  }

  static void logout() {
    _currentUser = null;
  }
  
  /// Sync user data from Firebase to local AuthService
  static Future<void> syncFromFirebase({
    required String uid,
    required String name,
    required String email,
    required String role,
    String phone = '',
  }) async {
    _currentUser = User(
      id: int.tryParse(uid.hashCode.toString()) ?? 0,
      name: name,
      email: email,
      password: '',
      role: role,
      phone: phone,
      profileImage: '',
      headline: role == 'employer' ? 'Company Recruitment' : 'Job Seeker',
      location: 'Phnom Penh, Cambodia',
    );
  }
}
