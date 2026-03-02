import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/screens/jobs/success_screen.dart';
import 'package:okah_thmey/models/job_model.dart';
import 'package:okah_thmey/services/firebase_application_service.dart';
import 'package:okah_thmey/services/firebase_auth_service.dart';
import 'package:okah_thmey/services/firebase_storage_service.dart';
import 'package:okah_thmey/services/firebase_job_service.dart';
import 'package:okah_thmey/utils/alert_service.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'dart:typed_data';

class ApplyScreen extends StatefulWidget {
  final Job job;
  const ApplyScreen({super.key, required this.job});

  @override
  State<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends State<ApplyScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _coverLetterController = TextEditingController();
  bool _isLoading = false;
  bool _isUploading = false;
  File? _selectedFile;
  Uint8List? _selectedFileBytes;
  String? _fileName;
  int? _fileSize;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    final user = FirebaseAuthService.currentUser;
    if (user != null) {
      _emailController.text = user.email ?? '';
    }
  }

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final platformFile = result.files.first;
        
        // Get file size
        int fileSize;
        if (kIsWeb) {
          fileSize = platformFile.bytes?.length ?? 0;
        } else {
          fileSize = platformFile.size;
        }
        
        // Check file size (max 10MB)
        if (fileSize > 10 * 1024 * 1024) {
          AlertService.showError(context, 'File size must be less than 10MB');
          return;
        }

        setState(() {
          _fileName = platformFile.name;
          _fileSize = fileSize;
          
          if (kIsWeb) {
            // On web, store bytes
            _selectedFileBytes = platformFile.bytes;
            _selectedFile = null;
          } else {
            // On mobile, store File
            _selectedFile = File(platformFile.path!);
            _selectedFileBytes = null;
          }
        });
      }
    } catch (e) {
      print('Error picking file: $e');
      AlertService.showError(context, 'Failed to pick file');
    }
  }

  Future<String?> _uploadResume() async {
    if (_selectedFile == null && _selectedFileBytes == null) return null;
    
    setState(() => _isUploading = true);
    
    try {
      final userId = FirebaseAuthService.currentUser?.uid ?? '';
      String url;
      
      if (kIsWeb && _selectedFileBytes != null) {
        // Web upload using bytes
        url = await FirebaseStorageService.uploadResumeBytes(
          _selectedFileBytes!, 
          _fileName!, 
          userId
        );
      } else {
        // Mobile upload using File
        url = await FirebaseStorageService.uploadResume(_selectedFile!, userId);
      }
      
      setState(() => _isUploading = false);
      return url;
    } catch (e) {
      setState(() => _isUploading = false);
      print('Error uploading resume: $e');
      return null;
    }
  }

  void _removeFile() {
    setState(() {
      _selectedFile = null;
      _selectedFileBytes = null;
      _fileName = null;
      _fileSize = null;
    });
  }

  void _submitApplication() async {
    // Validate
    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _phoneController.text.isEmpty) {
      AlertService.showError(context, 'Please fill in all required fields');
      return;
    }

    if (_selectedFile == null && _selectedFileBytes == null) {
      AlertService.showError(context, 'Please upload your resume');
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      // Upload resume first
      final resumeUrl = await _uploadResume();
      if (resumeUrl == null && (_selectedFile != null || _selectedFileBytes != null)) {
        if (mounted) {
          setState(() => _isLoading = false);
          AlertService.showError(context, 'Failed to upload resume. Please try again.');
        }
        return;
      }
      
      // Get current user ID and submit application
      final userId = FirebaseAuthService.currentUser?.uid ?? '';
      final userName = _nameController.text.trim();
      final userEmail = _emailController.text.trim();
      final userPhone = _phoneController.text.trim();
      
      final success = await FirebaseApplicationService.applyForJob(
        jobId: widget.job.id,
        jobTitle: widget.job.title,
        companyName: widget.job.companyName ?? '',
        employerId: widget.job.employerId,
        userId: userId,
        userName: userName,
        userEmail: userEmail,
        userPhone: userPhone,
        resumeUrl: resumeUrl ?? '',
        coverLetter: _coverLetterController.text,
      );
      
      if (mounted) {
        setState(() => _isLoading = false);
        if (success != null) {
          // Increment job application count
          await FirebaseJobService.incrementApplicationCount(widget.job.id);
          
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => SuccessScreen(job: widget.job)),
          );
        } else {
          AlertService.showError(context, 'You have already applied for this job.');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AlertService.showError(context, 'Failed to submit application: $e');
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
            GestureDetector(
              onTap: _isUploading ? null : _pickFile,
              child: (_selectedFile != null || _selectedFileBytes != null) 
                ? _buildSelectedFileCard()
                : _buildUploadPlaceholder(),
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('About You'),
            const SizedBox(height: 8),
            TextField(
              controller: _coverLetterController,
              maxLines: 4,
              decoration: const InputDecoration(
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

  Widget _buildUploadPlaceholder() {
    return Container(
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
    );
  }

  Widget _buildSelectedFileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.accentEmerald.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.accentEmerald.withOpacity(0.3), width: 2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.accentEmerald.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.insert_drive_file_rounded, color: AppTheme.accentEmerald, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _fileName ?? 'Resume file',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppTheme.neutralDark),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  _isUploading ? 'Uploading...' : 'Ready to submit',
                  style: TextStyle(fontSize: 12, color: AppTheme.accentEmerald, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          if (!_isUploading)
            IconButton(
              onPressed: _removeFile,
              icon: const Icon(Icons.close_rounded, color: Colors.red, size: 20),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          if (_isUploading)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
    );
  }
}
