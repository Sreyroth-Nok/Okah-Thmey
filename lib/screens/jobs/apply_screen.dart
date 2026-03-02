import 'package:flutter/material.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/screens/jobs/success_screen.dart';
import 'package:okah_thmey/models/job_model.dart';
import 'package:okah_thmey/services/firebase_application_service.dart';
import 'package:okah_thmey/services/firebase_auth_service.dart';
import 'package:okah_thmey/utils/alert_service.dart';

class ApplyScreen extends StatefulWidget {
  final Job job;
  const ApplyScreen({super.key, required this.job});

  @override
  State<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends State<ApplyScreen> {
  final _nameController = TextEditingController(text: 'John Doe');
  final _emailController = TextEditingController(text: 'john.doe@example.com');
  final _phoneController = TextEditingController(text: '+855 12 345 678');
  bool _isLoading = false;

  void _submitApplication() async {
    setState(() => _isLoading = true);
    
    // Get current user ID and submit application
    final userId = FirebaseAuthService.currentUser?.uid ?? '';
    final jobId = widget.job.id.toString();
    final resumeId = '1'; // Default resume for now
    
    final success = await FirebaseApplicationService.applyForJob(
      jobId: jobId,
      userId: userId,
      resumeId: resumeId,
    );
    
    if (mounted) {
      setState(() => _isLoading = false);
      if (success != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => SuccessScreen(job: widget.job)),
        );
      } else {
        AlertService.showError(context, 'You have already applied for this job.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: AppBar(
        title: const Text('Job Application'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppTheme.neutralDark),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Personal Information'),
            _buildFieldLabel('Full Name'),
            TextField(controller: _nameController, decoration: const InputDecoration(fillColor: AppTheme.backgroundWhite)),
            const SizedBox(height: 16),
            _buildFieldLabel('Email Address'),
            TextField(controller: _emailController, decoration: const InputDecoration(fillColor: AppTheme.backgroundWhite)),
            const SizedBox(height: 16),
            _buildFieldLabel('Phone Number'),
            TextField(controller: _phoneController, decoration: const InputDecoration(fillColor: AppTheme.backgroundWhite)),
            const SizedBox(height: 32),
            _buildSectionTitle('RESUME / CV'),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.2), width: 2, style: BorderStyle.solid),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryBlue.withOpacity(0.04),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.description_rounded, color: AppTheme.primaryBlue, size: 32),
                  ),
                  const SizedBox(height: 16),
                  Text('Upload your resume', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppTheme.neutralDark)),
                  const SizedBox(height: 4),
                  Text('PDF, DOCX up to 10MB', style: TextStyle(fontSize: 12, color: AppTheme.neutralGray, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('About You'),
            const SizedBox(height: 8),
            const TextField(
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Tell us why you\'re a great fit for this role...',
                fillColor: AppTheme.backgroundWhite,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(value: true, onChanged: (v) {}, activeColor: AppTheme.primaryBlue),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'I agree to the Terms of Service and Privacy Policy. I authorize the company to contact me regarding this application.',
                    style: TextStyle(fontSize: 12, color: AppTheme.textGray),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: _submitApplication,
                  style: ElevatedButton.styleFrom(
                    elevation: 8,
                    shadowColor: AppTheme.primaryBlue.withOpacity(0.3),
                  ),
                  child: const Text('Submit Application'),
                ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'Your application will be sent directly to the hiring team.',
                style: TextStyle(fontSize: 12, color: AppTheme.textLightGray),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title, 
        style: TextStyle(
          fontSize: 13, 
          fontWeight: FontWeight.w900, 
          color: AppTheme.neutralLightGray,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        label, 
        style: TextStyle(
          fontSize: 13, 
          fontWeight: FontWeight.w700, 
          color: AppTheme.neutralDark,
        ),
      ),
    );
  }
}
