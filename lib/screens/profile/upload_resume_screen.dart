import 'package:flutter/material.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/screens/home/discovery_screen.dart';

class UploadResumeScreen extends StatefulWidget {
  const UploadResumeScreen({super.key});

  @override
  State<UploadResumeScreen> createState() => _UploadResumeScreenState();
}

class _UploadResumeScreenState extends State<UploadResumeScreen> {
  bool _isUploading = false;
  bool _isSuccess = false;

  void _simulateUpload() async {
    setState(() => _isUploading = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _isUploading = false;
        _isSuccess = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isSuccess) return _buildSuccessView(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: AppBar(
        title: const Text('Upload Resume'),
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
            const Text('Step 2 of 3', style: TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w900, fontSize: 13)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: const LinearProgressIndicator(
                value: 0.66, 
                backgroundColor: AppTheme.borderSubtle, 
                color: AppTheme.primaryBlue,
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 48),
            // Upload Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.2), width: 2, style: BorderStyle.solid),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryBlue.withOpacity(0.04),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.cloud_upload_rounded, color: AppTheme.primaryBlue, size: 48),
                  ),
                  const SizedBox(height: 24),
                  const Text('Tap to upload resume', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppTheme.neutralDark, letterSpacing: -0.5)),
                  const SizedBox(height: 8),
                  const Text('Support PDF, DOCX up to 5MB', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: AppTheme.neutralGray, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _isUploading ? null : _simulateUpload,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(160, 52),
                      elevation: 8,
                      shadowColor: AppTheme.primaryBlue.withOpacity(0.3),
                    ),
                    child: _isUploading 
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white)) 
                      : const Text('Select File'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            const SizedBox(height: 32),
            const Text('Recently Uploaded', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
            const SizedBox(height: 16),
            _buildFileItem('Senior_Product_Designer_Resume.pdf', '2.4 MB • Uploaded Oct 12, 2023', Colors.red),
            _buildFileItem('Draft_Resume_V2.docx', '850 KB • Uploaded Oct 10, 2023', Colors.blue),
            const SizedBox(height: 32),
            ElevatedButton(onPressed: () {}, child: const Text('Upload & Continue')),
            const SizedBox(height: 12),
            Center(child: TextButton(onPressed: () {}, child: const Text('Skip for now', style: TextStyle(color: AppTheme.textGray, fontWeight: FontWeight.bold)))),
            const SizedBox(height: 24),
            const Text(
              'By uploading, you agree to our Terms of Service and Privacy Policy.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: AppTheme.textLightGray),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileItem(String name, String info, Color iconColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderSubtle.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.neutralDark.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1), 
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.description_rounded, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppTheme.neutralDark, letterSpacing: -0.3)),
                const SizedBox(height: 2),
                Text(info, style: const TextStyle(fontSize: 11, color: AppTheme.neutralGray, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundColor: Colors.greenAccent,
                child: Icon(Icons.check, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 32),
              const Text('Resume Uploaded Successfully!', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
              const SizedBox(height: 16),
              const Text('Your resume is now ready to be used for your job applications.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textGray, fontSize: 14)),
              const SizedBox(height: 48),
              ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('View Profile')),
              const SizedBox(height: 12),
              TextButton(onPressed: () {
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const DiscoveryScreen()), (r) => false);
              }, child: const Text('Go to Home', style: TextStyle(color: AppTheme.textGray, fontWeight: FontWeight.bold))),
            ],
          ),
        ),
      ),
    );
  }
}
