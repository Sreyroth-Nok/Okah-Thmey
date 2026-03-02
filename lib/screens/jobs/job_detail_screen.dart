import 'package:flutter/material.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/screens/jobs/apply_screen.dart';
import 'package:okah_thmey/models/job_model.dart';
import 'package:okah_thmey/services/firebase_job_service.dart';
import 'package:okah_thmey/services/firebase_saved_job_service.dart';
import 'package:okah_thmey/services/firebase_auth_service.dart';
import 'package:okah_thmey/services/auth_service.dart';
import 'package:okah_thmey/screens/auth/guest_prompt_screen.dart';

class JobDetailScreen extends StatefulWidget {
  final Job? job;
  const JobDetailScreen({super.key, this.job});

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  bool _isSaved = false;
  late Job _job;

  @override
  void initState() {
    super.initState();
    // Default demo job if none provided
    _job = widget.job ?? Job(
      id: 0,
      companyId: 0,
      title: 'Senior Product Designer',
      description: 'We are looking for a visionary Senior Product Designer to join our core product team. You will be responsible for shaping the future of our AI-driven analytics platform, working closely with engineering and product management to deliver seamless user experiences.',
      salary: 150000,
      location: 'San Francisco, CA',
      categoryId: 2,
      status: 'active',
      createdAt: DateTime.now(),
    );
    _checkSavedStatus();
  }

  void _checkSavedStatus() async {
    final userId = FirebaseAuthService.currentUser?.uid ?? '';
    final saved = await FirebaseSavedJobService.isJobSaved(_job.id.toString(), userId);
    if (mounted) setState(() => _isSaved = saved);
  }

  void _toggleSave() async {
    final firebaseUser = FirebaseAuthService.currentUser;
    
    // Check if user is logged in
    if (firebaseUser == null) {
      _showGuestPrompt('Save Jobs You Love', 'Join Okah Thmey to save jobs and build your career list.', Icons.bookmark_rounded);
      return;
    }

    final userId = firebaseUser.uid;
    final success = await FirebaseSavedJobService.toggleSaveJob(_job.id.toString(), userId);
    if (success && mounted) {
      setState(() => _isSaved = !_isSaved);
      // Show feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isSaved ? 'Job saved!' : 'Job removed from saved'),
          duration: const Duration(seconds: 2),
        ),
      );
    } else if (mounted) {
      // If toggle returned false, just update UI
      final isNowSaved = await FirebaseSavedJobService.isJobSaved(_job.id.toString(), userId);
      if (mounted) {
        setState(() => _isSaved = isNowSaved);
      }
    }
  }

  void _showGuestPrompt(String title, String subtitle, IconData icon) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: AppTheme.backgroundWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.neutralLightGray.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: GuestPromptScreen(
                title: title,
                subtitle: subtitle,
                icon: icon,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppTheme.neutralDark),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: _isSaved ? AppTheme.primaryBlue : AppTheme.neutralDark,
            ),
            onPressed: _toggleSave,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Hero(
                    tag: 'logo-${_job.title}', 
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        const Icon(Icons.business_rounded, color: Colors.orange, size: 50),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(_job.title, 
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppTheme.neutralDark, letterSpacing: -1.0)
                  ),
                  const SizedBox(height: 8),
                  Text('CloudScale AI • ${_job.location}', 
                    style: const TextStyle(color: AppTheme.neutralGray, fontSize: 16, fontWeight: FontWeight.w500)
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildBadge('FULL-TIME', Icons.access_time_filled_rounded),
                      _buildBadge('\$${(_job.salary/1000).toStringAsFixed(0)}K - \$${(_job.salary/1000 + 20).toStringAsFixed(0)}K', Icons.payments_rounded),
                      _buildBadge('REMOTE', Icons.home_work_rounded),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Divider(height: 1, color: AppTheme.borderSubtle),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Job Description', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.neutralDark, letterSpacing: -0.5)),
                  const SizedBox(height: 16),
                  Text(
                    _job.description,
                    style: const TextStyle(color: AppTheme.neutralGray, height: 1.8, fontSize: 16, fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 32),
                  const Text('Requirements', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.neutralDark, letterSpacing: -0.5)),
                  const SizedBox(height: 16),
                  _buildListItem('5+ years of experience designing complex SaaS products.'),
                  _buildListItem('Strong portfolio demonstrating high-fidelity UI and UX research.'),
                  _buildListItem('Expertise in Figma and maintaining design systems.'),
                  _buildListItem('Strong communication and collaboration skills.'),
                  const SizedBox(height: 32),
                  // const Text('Benefits', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.neutralDark, letterSpacing: -0.5)),
                  // const SizedBox(height: 20),
                  // GridView.count(
                  //   shrinkWrap: true,
                  //   physics: const NeverScrollableScrollPhysics(),
                  //   crossAxisCount: 2,
                  //   mainAxisSpacing: 16,
                  //   crossAxisSpacing: 16,
                  //   childAspectRatio: 1.3,
                  //   children: [
                  //     _buildBenefitItem(Icons.health_and_safety_rounded, 'Health Insurance', 'Full Coverage'),
                  //     _buildBenefitItem(Icons.timer_rounded, 'Flexible PTO', 'Unlimited'),
                  //     _buildBenefitItem(Icons.laptop_chromebook_rounded, 'Tech Stipend', '\$2,500/yr'),
                  //     _buildBenefitItem(Icons.trending_up_rounded, 'Stock Options', 'Pre-IPO'),
                  //   ],
                  // ),
                  const SizedBox(height: 32),
                  const Text('Location', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.neutralDark, letterSpacing: -0.5)),
                  const SizedBox(height: 16),
                  Container(
                    height: 180,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.borderSubtle.withOpacity(0.5)),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.location_on_rounded, color: AppTheme.primaryBlue, size: 40),
                          const SizedBox(height: 8),
                          const Text('View on Map', style: TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 120), // Space for FAB
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ElevatedButton(
          onPressed: () {
            final firebaseUser = FirebaseAuthService.currentUser;
            if (firebaseUser == null) {
              _showGuestPrompt('Apply for Jobs', 'Sign up to submit applications, track your progress, and get hired.', Icons.assignment_turned_in_rounded);
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ApplyScreen(job: _job)),
              );
            }
          },
          child: const Text('Apply Now'),
        ),
      ),
    );
  }

  Widget _buildBadge(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.primaryBlue),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.primaryBlue)),
        ],
      ),
    );
  }

  Widget _buildListItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppTheme.primaryBlue,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(text, style: const TextStyle(color: AppTheme.neutralGray, fontSize: 15, fontWeight: FontWeight.w500, height: 1.5))),
        ],
      ),
    );
  }

  Widget _buildBenefitItem(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.neutralDark.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: AppTheme.borderSubtle.withValues(alpha: 0.5)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           Icon(icon, color: AppTheme.primaryBlue, size: 28),
           const SizedBox(height: 12),
           Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.neutralDark)),
           const SizedBox(height: 4),
           Text(subtitle, style: const TextStyle(fontSize: 11, color: AppTheme.neutralGray, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
