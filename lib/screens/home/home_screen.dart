import 'package:flutter/material.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/screens/home/discovery_screen.dart';
import 'package:okah_thmey/screens/jobs/job_listing_screen.dart';
import 'package:okah_thmey/screens/jobs/saved_jobs_screen.dart';
import 'package:okah_thmey/screens/messages/messages_screen.dart';
import 'package:okah_thmey/screens/profile/profile_screen.dart';
import 'package:okah_thmey/services/auth_service.dart';
import 'package:okah_thmey/screens/jobs/applications_screen.dart';
import 'package:okah_thmey/screens/employer/employer_dashboard_screen.dart';
import 'package:okah_thmey/screens/employer/employer_jobs_screen.dart';
import 'package:okah_thmey/screens/employer/employer_applicants_screen.dart';
import 'package:okah_thmey/screens/auth/guest_prompt_screen.dart';
import 'package:okah_thmey/services/translation_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  late List<Widget> _pages;
  late List<Map<String, dynamic>> _navItems;
  final String _role = AuthService.currentUser?.role ?? 'job_seeker';

  @override
  void initState() {
    super.initState();
    _setupNavigation();
  }

  void _setupNavigation() {
    if (_role == 'employer') {
      _pages = [
        const EmployerDashboardScreen(),
        const EmployerJobsScreen(),
        const MessagesScreen(),
        const ProfileScreen(),
      ];
      _navItems = [
        {'icon': Icons.dashboard_rounded, 'label': 'Dashboard'},
        {'icon': Icons.work_outline_rounded, 'label': TranslationService.translate('myJobs')},
        {'icon': Icons.message_rounded, 'label': TranslationService.translate('messages')},
        {'icon': Icons.business_rounded, 'label': TranslationService.translate('profile')},
      ];
    } else if (_role == 'guest') {
      _pages = [
        const DiscoveryScreen(),
        const GuestPromptScreen(title: 'Save Jobs You Love', subtitle: 'Create an account to save jobs and apply later.', icon: Icons.bookmark_rounded),
        const GuestPromptScreen(title: 'Track Applications', subtitle: 'Join Okah Thmey to manage and track all your job applications.', icon: Icons.assignment_turned_in_rounded),
        const GuestPromptScreen(title: 'Message Employers', subtitle: 'Log in to connect and chat directly with recruiters.', icon: Icons.message_rounded),
        const GuestPromptScreen(title: 'Set Up Your Profile', subtitle: 'Create a profile to stand out to employers and get discovered.', icon: Icons.person_rounded),
      ];
      _navItems = [
        {'icon': Icons.home_rounded, 'label': TranslationService.translate('home')},
        {'icon': Icons.bookmark_rounded, 'label': TranslationService.translate('saved')},
        {'icon': Icons.assignment_turned_in_rounded, 'label': TranslationService.translate('applications')},
        {'icon': Icons.message_rounded, 'label': TranslationService.translate('messages')},
        {'icon': Icons.person_rounded, 'label': TranslationService.translate('profile')},
      ];
    } else {
      _pages = [
        const DiscoveryScreen(),
        const SavedJobsScreen(),
        const ApplicationsScreen(),
        const MessagesScreen(),
        const ProfileScreen(),
      ];
      _navItems = [
        {'icon': Icons.home_rounded, 'label': TranslationService.translate('home')},
        {'icon': Icons.bookmark_rounded, 'label': TranslationService.translate('saved')},
        {'icon': Icons.assignment_turned_in_rounded, 'label': TranslationService.translate('applications')},
        {'icon': Icons.message_rounded, 'label': TranslationService.translate('messages')},
        {'icon': Icons.person_rounded, 'label': TranslationService.translate('profile')},
      ];
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.neutralDark.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(_navItems.length, (index) {
          final item = _navItems[index];
          return _buildNavItem(item['icon'], item['label'], index);
        }),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlue.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.primaryBlue : AppTheme.neutralLightGray,
              size: 24,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.primaryBlue,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      body: _pages[_selectedIndex],
      bottomNavigationBar: _buildBottomNav(),
    );
  }
}
