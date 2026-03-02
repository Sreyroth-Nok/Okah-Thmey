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
  final _salaryMinController = TextEditingController();
  final _salaryMaxController = TextEditingController();
  final _locationController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _requirementsController = TextEditingController();
  final _benefitsController = TextEditingController();
  
  String _selectedCategoryId = '1';
  String _selectedJobType = 'Full-time';
  String _selectedWorkMode = 'On-site';
  String _selectedExperienceLevel = 'Mid Level';
  bool _isLoading = false;

  final List<Map<String, dynamic>> _categories = [
    {'id': '1', 'name': 'Technology'},
    {'id': '2', 'name': 'Design'},
    {'id': '3', 'name': 'Marketing'},
    {'id': '4', 'name': 'Finance'},
    {'id': '5', 'name': 'Engineering'},
    {'id': '6', 'name': 'Sales'},
    {'id': '7', 'name': 'HR'},
    {'id': '8', 'name': 'Other'},
  ];

  final List<String> _jobTypes = ['Full-time', 'Part-time', 'Contract', 'Internship', 'Freelance'];
  final List<String> _workModes = ['On-site', 'Remote', 'Hybrid'];
  final List<String> _experienceLevels = ['Entry Level', 'Mid Level', 'Senior Level', 'Lead', 'Executive'];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _salaryMinController.dispose();
    _salaryMaxController.dispose();
    _locationController.dispose();
    _companyNameController.dispose();
    _requirementsController.dispose();
    _benefitsController.dispose();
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
      
      // Parse salary values
      final salaryMin = double.tryParse(_salaryMinController.text.trim()) ?? 0;
      final salaryMax = double.tryParse(_salaryMaxController.text.trim()) ?? 0;
      
      // Parse requirements and benefits as lists
      final requirements = _requirementsController.text.trim().isEmpty 
          ? <String>[] 
          : _requirementsController.text.trim().split('\n').cast<String>();
      final benefits = _benefitsController.text.trim().isEmpty 
          ? <String>[] 
          : _benefitsController.text.trim().split('\n').cast<String>();
      
      // Create company ID
      final companyId = 'company_${DateTime.now().millisecondsSinceEpoch}';
      
      // Create job in Firestore
      final jobId = await FirebaseJobService.createJob(
        employerId: employerId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        location: _locationController.text.trim(),
        categoryId: _selectedCategoryId,
        companyId: companyId,
        companyName: _companyNameController.text.trim(),
        requirements: requirements,
        benefits: benefits,
        salaryMin: salaryMin,
        salaryMax: salaryMax,
        jobType: _selectedJobType,
        workMode: _selectedWorkMode,
        experienceLevel: _selectedExperienceLevel,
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
                  child: DropdownButton<String>(
                    value: _selectedCategoryId,
                    isExpanded: true,
                    items: _categories.map((cat) {
                      return DropdownMenuItem<String>(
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

              // Job Type
              _buildSectionTitle('Job Type'),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedJobType,
                    isExpanded: true,
                    items: _jobTypes.map((type) {
                      return DropdownMenuItem<String>(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedJobType = value!);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Work Mode
              _buildSectionTitle('Work Mode'),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedWorkMode,
                    isExpanded: true,
                    items: _workModes.map((mode) {
                      return DropdownMenuItem<String>(
                        value: mode,
                        child: Text(mode),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedWorkMode = value!);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Experience Level
              _buildSectionTitle('Experience Level'),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedExperienceLevel,
                    isExpanded: true,
                    items: _experienceLevels.map((level) {
                      return DropdownMenuItem<String>(
                        value: level,
                        child: Text(level),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedExperienceLevel = value!);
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

              // Salary Range
              _buildSectionTitle('Monthly Salary Range (USD)'),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _salaryMinController,
                      decoration: _inputDecoration('Min: e.g., 1000'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter min salary';
                        }
                        if (double.tryParse(value.trim()) == null) {
                          return 'Enter a valid number';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _salaryMaxController,
                      decoration: _inputDecoration('Max: e.g., 2000'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter max salary';
                        }
                        if (double.tryParse(value.trim()) == null) {
                          return 'Enter a valid number';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Description
              _buildSectionTitle('Job Description'),
              TextFormField(
                controller: _descriptionController,
                decoration: _inputDecoration('Describe the job responsibilities...'),
                maxLines: 6,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter job description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Requirements
              _buildSectionTitle('Requirements (one per line)'),
              TextFormField(
                controller: _requirementsController,
                decoration: _inputDecoration('• 3+ years of experience\n• Flutter/Dart proficiency\n• Firebase experience'),
                maxLines: 4,
              ),
              const SizedBox(height: 24),

              // Benefits
              _buildSectionTitle('Benefits (one per line)'),
              TextFormField(
                controller: _benefitsController,
                decoration: _inputDecoration('• Competitive salary\n• Health insurance\n• Remote work option'),
                maxLines: 4,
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
