import 'package:flutter/material.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/models/application_model.dart';
import 'package:okah_thmey/models/job_model.dart';
import 'package:okah_thmey/services/firebase_job_service.dart';
import 'package:okah_thmey/services/firebase_application_service.dart';
import 'package:okah_thmey/services/firebase_auth_service.dart';
import 'package:okah_thmey/screens/jobs/job_detail_screen.dart';
import 'package:okah_thmey/utils/alert_service.dart';

class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  List<Application> _applications = [];
  Map<String, Job> _jobsMap = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  void _loadApplications() async {
    try {
      final userId = FirebaseAuthService.currentUser?.uid ?? '';
      final applications = await FirebaseApplicationService.getUserApplications(userId);
      final allJobs = await FirebaseJobService.getJobs();

      // Create a map of jobId to Job
      final jobsMap = <String, Job>{};
      for (var job in allJobs) {
        jobsMap[job.id] = job;
      }

      if (mounted) {
        setState(() {
          _applications = applications;
          _jobsMap = jobsMap;
          _isLoading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _isLoading = false);
        AlertService.showError(context, 'Error loading applications');
      }
    }
  }

  void _withdrawApplication(String applicationId) async {
    final confirmed = await AlertService.showConfirmationDialog(
      context,
      'Withdraw Application',
      'Are you sure you want to withdraw this application?',
    );

    if (confirmed == true) {
      final success = await FirebaseApplicationService.withdrawApplication(
        applicationId,
      );
      if (success && mounted) {
        setState(() {
          _applications.removeWhere((app) => app.id == applicationId);
        });
        AlertService.showSuccess(context, 'Application withdrawn');
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppTheme.accentAmber;
      case 'accepted':
        return AppTheme.accentEmerald;
      case 'rejected':
        return Colors.red;
      default:
        return AppTheme.neutralGray;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'accepted':
        return 'Accepted';
      case 'rejected':
        return 'Rejected';
      default:
        return status;
    }
  }

  Widget _buildApplicationCard(Application application) {
    final job = _jobsMap[application.jobId];
    if (job == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppTheme.neutralDark.withOpacity(0.04),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
        border: Border.all(color: AppTheme.borderSubtle.withOpacity(0.5)),
      ),
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => JobDetailScreen(job: job),
            ),
          );
          _loadApplications();
        },
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.business_rounded,
                      size: 32,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.neutralDark,
                            letterSpacing: -0.5,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Applied on ${application.appliedAt.day} ${_getMonthName(application.appliedAt.month)}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.neutralGray,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      _buildTag(Icons.location_on_rounded, job.location),
                      const SizedBox(width: 8),
                      _buildTag(
                        Icons.monetization_on_rounded, 
                        job.salaryMin != null && job.salaryMax != null && job.salaryMin! > 0 && job.salaryMax! > 0
                          ? '\${job.salaryMin!.toInt()} - \${job.salaryMax!.toInt()}'
                          : 'Negotiable'
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(application.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _getStatusText(application.status),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: _getStatusColor(application.status),
                      ),
                    ),
                  ),
                ],
              ),
              if (application.status == 'pending') ...[
                const SizedBox(height: 20),
                Divider(color: AppTheme.borderSubtle.withOpacity(0.5)),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => _withdrawApplication(application.id),
                    icon: const Icon(Icons.cancel_outlined, size: 18, color: Colors.red),
                    label: const Text(
                      'Withdraw Application',
                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.backgroundWhite,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderSubtle.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppTheme.neutralGray),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppTheme.neutralGray, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: AppBar(
        title: const Text('My Applications'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _applications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.work_outline, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No applications yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Apply to jobs to see them here',
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () async {
                _loadApplications();
              },
              color: AppTheme.primaryBlue,
              child: ListView.builder(
                padding: const EdgeInsets.all(24),
                itemCount: _applications.length,
                itemBuilder: (context, index) {
                  return _buildApplicationCard(_applications[index]);
                },
              ),
            ),
    );
  }
}
