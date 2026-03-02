import 'package:flutter/material.dart';
import 'package:okah_thmey/models/resume_model.dart';
import 'package:okah_thmey/services/resume_service.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/utils/alert_service.dart';

class ResumeCreateScreen extends StatefulWidget {
  final Resume? resume;

  const ResumeCreateScreen({super.key, this.resume});

  @override
  State<ResumeCreateScreen> createState() => _ResumeCreateScreenState();
}

class _ResumeCreateScreenState extends State<ResumeCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _skillsController;
  late TextEditingController _educationController;
  late TextEditingController _experienceController;
  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.resume != null;
    _skillsController = TextEditingController(text: widget.resume?.skills ?? '');
    _educationController = TextEditingController(text: widget.resume?.education ?? '');
    _experienceController = TextEditingController(text: widget.resume?.experience ?? '');
  }

  @override
  void dispose() {
    _skillsController.dispose();
    _educationController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  void _saveResume() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (_isEditing) {
        final success = await ResumeService.updateResume(
          id: widget.resume!.id,
          skills: _skillsController.text.trim(),
          education: _educationController.text.trim(),
          experience: _experienceController.text.trim(),
        );

        if (success && mounted) {
          AlertService.showSuccess(context, 'Resume updated successfully!');
          Navigator.pop(context, true);
        }
      } else {
        final resume = await ResumeService.createResume(
          skills: _skillsController.text.trim(),
          education: _educationController.text.trim(),
          experience: _experienceController.text.trim(),
        );

        if (resume != null && mounted) {
          AlertService.showSuccess(context, 'Resume created successfully!');
          Navigator.pop(context, true);
        }
      }
    } catch (error) {
      if (mounted) {
        AlertService.showError(context, 'Failed to save resume: ${error.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Resume' : 'Build Resume'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _saveResume,
            icon: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryBlue),
                  )
                : const Icon(Icons.check_circle_rounded, color: AppTheme.primaryBlue, size: 28),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryBlue.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.rocket_launch_rounded,
                        size: 56,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _isEditing ? 'Pulse Up Your Profile' : 'Supercharge Your Career',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Highlight your best skills and experience',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _buildSectionHeader('PROFESSIONAL SKILLS'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _skillsController,
                  decoration: const InputDecoration(
                    hintText: 'e.g., Flutter, Dart, Firebase, AI Design...',
                    prefixIcon: Icon(Icons.psychology_rounded),
                  ),
                  maxLines: 3,
                  validator: (value) => value?.isEmpty ?? true ? 'Please enter skills' : null,
                ),
                const SizedBox(height: 28),
                _buildSectionHeader('EDUCATION HISTORY'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _educationController,
                  decoration: const InputDecoration(
                    hintText: 'e.g., MS in Computer Science, MIT...',
                    prefixIcon: Icon(Icons.school_rounded),
                  ),
                  maxLines: 3,
                  validator: (value) => value?.isEmpty ?? true ? 'Please enter education' : null,
                ),
                const SizedBox(height: 28),
                _buildSectionHeader('WORK EXPERIENCE'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _experienceController,
                  decoration: const InputDecoration(
                    hintText: 'e.g., Lead Developer @ Google...',
                    prefixIcon: Icon(Icons.work_rounded),
                  ),
                  maxLines: 4,
                  validator: (value) => value?.isEmpty ?? true ? 'Please enter experience' : null,
                ),
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: _isLoading ? null : _saveResume,
                  style: ElevatedButton.styleFrom(
                    elevation: 8,
                    shadowColor: AppTheme.primaryBlue.withOpacity(0.3),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
                        )
                      : Text(_isEditing ? 'Update Resume' : 'Celebrate Success'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w900,
        color: AppTheme.neutralLightGray,
        letterSpacing: 1.5,
      ),
    );
  }
             
}
