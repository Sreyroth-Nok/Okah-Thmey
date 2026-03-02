import 'package:flutter/material.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/services/firebase_job_service.dart';
import 'package:okah_thmey/services/firebase_auth_service.dart';
import 'package:okah_thmey/utils/alert_service.dart';

class CreateJobScreen extends StatefulWidget {
  const CreateJobScreen({super.key});

  @override
  State<CreateJobScreen> createState() => _CreateJobScreenState();
}

class _CreateJobScreenState extends State<CreateJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _salaryController = TextEditingController();
  final _locationController = TextEditingController();
  final _companyNameController = TextEditingController();
  
  int _selectedCategoryId = 1;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _categories = [
    {'id': 1, 'name': 'Technology'},
    {'id': 2, 'name': 'Design'},
    {'id': 3, 'name': 'Marketing'},
    {'id': 4, 'name': 'Finance'},
    {'id': 5, 'name': 'Engineering'},
    {'id': 6, 'name': 'Sales'},
    {'id': 7, 'name': 'HR'},
    {'id': 8, 'name': 'Other'},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _salaryController.dispose();
    _locationController.dispose();
    _companyNameController.dispose();
    super.dispose();
  }

  void _submitJob() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Check if user is logged in using Firebase Auth directly
      final user = FirebaseAuthService.firebaseUser;
      if (user == null) {
        if (mounted) {
          setState(() => _isLoading = false);
          AlertService.showError(context, 'Please log in to post a job');
        }
        return;
      }
      
      final employerId = user.uid;
      print('Creating job for employer: $employerId');
      
      // Create company first
      final companyId = DateTime.now().millisecondsSinceEpoch;
      
      // Create job in Firestore
      final jobId = await FirebaseJobService.createJob(
        employerId: employerId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        salary: double.tryParse(_salaryController.text.trim()) ?? 0,
        location: _locationController.text.trim(),
        categoryId: _selectedCategoryId,
        companyId: companyId,
        companyName: _companyNameController.text.trim(),
      );

      if (mounted) {
        setState(() => _isLoading = false);
        
        if (jobId != null) {
          print('Job created successfully with ID: $jobId');
          AlertService.showSuccess(context, 'Job posted successfully!');
          Navigator.pop(context, true);
        } else {
          AlertService.showError(context, 'Failed to post job. Please try again.');
        }
      }
    } catch (e) {
      print('Error creating job: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        AlertService.showError(context, 'Error: ${e.toString()}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: AppBar(
        title: const Text('Post New Job'),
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
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Job Title
              _buildSectionTitle('Job Title'),
              TextFormField(
                controller: _titleController,
                decoration: _inputDecoration('e.g., Flutter Developer'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter job title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Company Name
              _buildSectionTitle('Company Name'),
              TextFormField(
                controller: _companyNameController,
                decoration: _inputDecoration('e.g., Tech Solutions'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter company name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Category
              _buildSectionTitle('Category'),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _selectedCategoryId,
                    isExpanded: true,
                    items: _categories.map((cat) {
                      return DropdownMenuItem<int>(
                        value: cat['id'],
                        child: Text(cat['name']),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedCategoryId = value!);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Location
              _buildSectionTitle('Location'),
              TextFormField(
                controller: _locationController,
                decoration: _inputDecoration('e.g., Phnom Penh, Cambodia'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter location';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Salary
              _buildSectionTitle('Monthly Salary (USD)'),
              TextFormField(
                controller: _salaryController,
                decoration: _inputDecoration('e.g., 1500'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter salary';
                  }
                  if (double.tryParse(value.trim()) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Description
              _buildSectionTitle('Job Description'),
              TextFormField(
                controller: _descriptionController,
                decoration: _inputDecoration('Describe the job responsibilities and requirements...'),
                maxLines: 6,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter job description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 40),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitJob,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 8,
                    shadowColor: AppTheme.primaryBlue.withOpacity(0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Post Job',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: AppTheme.neutralDark,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppTheme.borderSubtle),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppTheme.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.red),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
}
