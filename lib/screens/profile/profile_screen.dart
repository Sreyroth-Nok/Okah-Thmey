import 'package:flutter/material.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/screens/profile/edit_profile_screen.dart';
import 'package:okah_thmey/utils/alert_service.dart';
import 'package:okah_thmey/screens/auth/auth_screen.dart';
import 'package:okah_thmey/services/firebase_auth_service.dart';
import 'package:okah_thmey/screens/settings/settings_screen.dart';
import 'package:okah_thmey/services/translation_service.dart';
import 'package:okah_thmey/screens/auth/guest_prompt_screen.dart';
import 'package:okah_thmey/screens/jobs/saved_jobs_screen.dart';
import 'package:okah_thmey/screens/jobs/applications_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _userData;
  bool _isLoading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final firebaseUser = FirebaseAuthService.firebaseUser;
    if (firebaseUser != null) {
      final data = await FirebaseAuthService.getUserData(firebaseUser.uid);
      if (mounted) {
        setState(() {
          _userData = data;
          _isLoggedIn = true;
          _isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _isLoggedIn = false;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // If not logged in, show guest prompt
    if (!_isLoggedIn) {
      return const GuestPromptScreen(
        title: 'Sign In to Your Account',
        subtitle: 'Create an account or sign in to view your profile, saved jobs, and applications.',
        icon: Icons.person_rounded,
      );
    }

    // Logged in user - show full profile
    return _buildLoggedInProfile();
  }

  Widget _buildLoggedInProfile() {
    final role = _userData?['role'] ?? 'job_seeker';
    final isEmployer = role == 'employer';
    final name = _userData?['name'] ?? 'User';
    final email = _userData?['email'] ?? '';
    final phone = _userData?['phone'] ?? '';

    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: AppBar(
        title: Text(isEmployer ? 'Company Profile' : TranslationService.translate('profile')),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),
            // Profile Header
            Center(
              child: Column(
                children: [
                   Container(
                     padding: const EdgeInsets.all(4),
                     decoration: BoxDecoration(
                       shape: BoxShape.circle,
                       border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.2), width: 2),
                     ),
                     child: CircleAvatar(
                        radius: 54,
                        backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'U',
                          style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue),
                        ),
                      ),
                   ),
                  const SizedBox(height: 20),
                  Text(name.isNotEmpty ? name : 'User', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppTheme.neutralDark, letterSpacing: -0.5)),
                  const SizedBox(height: 4),
                  Text(email.isNotEmpty ? email : (isEmployer ? 'Verified Employer' : 'Job Seeker'), style: const TextStyle(color: AppTheme.neutralGray, fontSize: 16, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                       Icon(Icons.phone_rounded, color: AppTheme.primaryBlue.withValues(alpha: 0.5), size: 14),
                      const SizedBox(width: 4),
                      Text(phone.isNotEmpty ? phone : 'Phone not set', style: const TextStyle(color: AppTheme.neutralLightGray, fontSize: 13, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            if (isEmployer) ...[
              _buildMenuSection('MANAGEMENT', [
                _buildMenuItem(Icons.business_rounded, 'Company Info', 'Update logo and description', onTap: () {
                  AlertService.showInfo(context, 'Coming Soon: Company profile editor');
                }),
                _buildMenuItem(Icons.people_alt_rounded, 'Team Members', 'Manage dashboard access', onTap: () {
                  AlertService.showInfo(context, 'Coming Soon: Team management');
                }),
              ]),
              _buildMenuSection('JOB POSTINGS', [
                _buildMenuItem(Icons.post_add_rounded, 'Post a Job', 'Create a new opening', onTap: () {
                  AlertService.showInfo(context, 'Use the Jobs tab to post new jobs');
                }),
                _buildMenuItem(Icons.analytics_outlined, 'Recruitment Stats', 'View application trends', onTap: () {
                  AlertService.showInfo(context, 'Detailed analytics coming soon');
                }),
              ]),
            ] else ...[
              // Show Applied Jobs and Saved Jobs for job seekers
              _buildMenuSection('MY JOBS', [
                _buildMenuItem(Icons.bookmark_rounded, TranslationService.translate('savedJobs'), 'View your saved jobs', onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const SavedJobsScreen()));
                }),
                _buildMenuItem(Icons.assignment_rounded, TranslationService.translate('myApplications'), 'Track your applications', onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const ApplicationsScreen()));
                }),
              ]),
              _buildMenuSection('PERSONAL INFORMATION', [
                _buildMenuItem(Icons.person_rounded, 'Edit Profile', 'Update your name and career headline', onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfileScreen()));
                }),
                _buildMenuItem(Icons.mail_rounded, 'Contact Details', 'Manage email and phone number', onTap: () {
                  AlertService.showInfo(context, 'Coming Soon: Contact management feature');
                }),
              ]),
               _buildMenuSection('JOB PREFERENCES', [
                _buildMenuItem(Icons.work_rounded, 'Desired Roles', role.isNotEmpty ? role : 'Not set', onTap: () {
                  AlertService.showInfo(context, 'Coming Soon: Role preferences');
                }),
                _buildMenuItem(Icons.payments_rounded, 'Salary & Location', 'Not specified', onTap: () {
                  AlertService.showInfo(context, 'Coming Soon: Salary preferences');
                }),
              ]),
              _buildMenuSection('DOCUMENTS', [
                _buildMenuItem(Icons.description_rounded, 'Resume & Portfolio', 'Main_Resume_2024.pdf', onTap: () {
                  AlertService.showInfo(context, 'Coming Soon: Document management');
                }),
              ]),
            ],

            _buildMenuSection('ACCOUNT SECURITY', [
              _buildMenuItem(Icons.lock_rounded, 'Change Password', 'Last updated 3 months ago', onTap: () {
                AlertService.showInfo(context, 'Coming Soon: Security settings');
              }),
              _buildMenuItem(Icons.verified_user_rounded, 'Two-Factor Auth', 'Secure your account with 2FA', isEnabled: true, onTap: () {
                AlertService.showSuccess(context, 'Two-Factor Authentication is already active');
              }),
            ]),
            _buildMenuSection('APP SETTINGS', [
              _buildMenuItem(Icons.settings_rounded, TranslationService.translate('settings'), TranslationService.translate('language') + ', ' + TranslationService.translate('theme'), onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
              }),
              _buildMenuItem(Icons.notifications_rounded, TranslationService.translate('notifications'), 'Manage push alerts and emails', onTap: () {
                AlertService.showInfo(context, 'Coming Soon: Notification settings');
              }),
              _buildMenuItem(Icons.dark_mode_rounded, TranslationService.translate('theme'), 'Light, Dark, or System Default', isThemeToggle: true, onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
              }),
            ]),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ElevatedButton(
                onPressed: () async {
                  await FirebaseAuthService.logout();
                  AlertService.showSuccess(context, 'Logged out successfully');
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const AuthScreen()),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.withValues(alpha: 0.08),
                  foregroundColor: Colors.red,
                  elevation: 0,
                  shadowColor: Colors.transparent,
                ),
                child: Text(TranslationService.translate('logout'), style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 32, top: 12, bottom: 12),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: AppTheme.neutralLightGray,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.borderSubtle.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                color: AppTheme.neutralDark.withOpacity(0.03),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(children: items),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String title, String subtitle, {bool isEnabled = false, bool isThemeToggle = false, VoidCallback? onTap}) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.primaryBlue.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppTheme.primaryBlue, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.neutralDark)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.neutralGray, fontWeight: FontWeight.w500)),
      trailing: isThemeToggle 
        ? Icon(Icons.toggle_on_rounded, color: AppTheme.primaryBlue, size: 40)
        : isEnabled 
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: AppTheme.accentEmerald.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: const Text('ACTIVE', style: TextStyle(fontSize: 10, color: AppTheme.accentEmerald, fontWeight: FontWeight.w900)),
            )
          : Icon(Icons.chevron_right_rounded, color: AppTheme.neutralLightGray.withOpacity(0.5)),
    );
  }
}
