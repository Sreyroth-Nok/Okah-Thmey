import 'package:flutter/material.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/models/job_model.dart';
import 'package:okah_thmey/services/firebase_job_service.dart';
import 'package:okah_thmey/services/firebase_saved_job_service.dart';
import 'package:okah_thmey/services/firebase_auth_service.dart';
import 'package:okah_thmey/utils/alert_service.dart';
import 'package:okah_thmey/screens/jobs/job_detail_screen.dart';

class SavedJobsScreen extends StatefulWidget {
  const SavedJobsScreen({super.key});

  @override
  State<SavedJobsScreen> createState() => _SavedJobsScreenState();
}

class _SavedJobsScreenState extends State<SavedJobsScreen> {
  int _activeTabIndex = 0;
  List<Job> _savedJobs = [];
  Map<String, String> _companyNames = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedJobs();
  }

  Future<void> _loadSavedJobs() async {
    setState(() => _isLoading = true);
    try {
      final userId = FirebaseAuthService.currentUser?.uid ?? '';
      if (userId.isEmpty) {
        setState(() => _isLoading = false);
        return;
      }
      
      final savedJobRefs = await FirebaseSavedJobService.getSavedJobs(userId);
      List<Job> loadedJobs = [];
      Map<String, String> companies = {};

      for (var ref in savedJobRefs) {
        final job = await FirebaseJobService.getJobById(ref.jobId);
        if (job != null) {
          loadedJobs.add(job);
          if (job.companyName != null && !companies.containsKey(job.companyId)) {
            companies[job.companyId] = job.companyName!;
          }
        }
      }

      if (mounted) {
        setState(() {
          _savedJobs = loadedJobs;
          _companyNames = companies;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AlertService.showError(context, 'Failed to load saved jobs');
      }
    }
  }

  Future<void> _deleteJob(Job job) async {
    final userId = FirebaseAuthService.currentUser?.uid ?? '';
    final jobIdToDelete = job.id;
    final success = await FirebaseSavedJobService.unsaveJob(jobIdToDelete, userId);
    if (success && mounted) {
      setState(() {
        _savedJobs.removeWhere((j) => j.id == job.id);
      });
      AlertService.showSuccess(context, 'Job removed from saved');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: AppBar(
        title: const Text('Saved Jobs'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            color: Colors.transparent,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  _buildTab('All Saved (${_savedJobs.length})', 0),
                  _buildTab('Closing Soon', 1),
                  _buildTab('Remote Only', 2),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _savedJobs.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.bookmark_border_rounded, size: 64, color: AppTheme.neutralLightGray.withOpacity(0.5)),
                            const SizedBox(height: 16),
                            const Text('No saved jobs yet', style: TextStyle(color: AppTheme.neutralGray, fontSize: 16, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(24),
                        itemCount: _savedJobs.length,
                        itemBuilder: (context, index) {
                          final job = _savedJobs[index];
                          return _buildSavedJobCard(
                            title: job.title,
                            company: job.companyName ?? _companyNames[job.companyId] ?? 'Loading...',
                            location: job.location,
                            salary: job.salaryRange,
                            logoColor: Colors.primaries[job.id.hashCode % Colors.primaries.length],
                            onDelete: () => _deleteJob(job),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => JobDetailScreen(job: job)),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    bool isSelected = _activeTabIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _activeTabIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlue : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppTheme.primaryBlue : AppTheme.borderSubtle.withOpacity(0.5)),
          boxShadow: isSelected ? [
            BoxShadow(
              color: AppTheme.primaryBlue.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ] : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppTheme.neutralGray,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildSavedJobCard({
    required String title,
    required String company,
    required String location,
    required String salary,
    required Color logoColor,
    required VoidCallback onDelete,
    required VoidCallback onTap,
    String? appliedStatus,
  }) {
    bool isApplied = appliedStatus != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTheme.borderSubtle.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.neutralDark.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: logoColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.business_rounded, color: logoColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppTheme.neutralDark, letterSpacing: -0.2), overflow: TextOverflow.ellipsis)),
                        GestureDetector(
                          onTap: onDelete,
                          child: const Icon(Icons.bookmark_rounded, color: AppTheme.primaryBlue, size: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(company, style: const TextStyle(color: AppTheme.neutralGray, fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.location_on_rounded, size: 12, color: AppTheme.neutralLightGray),
                        const SizedBox(width: 4),
                        Text(location, style: const TextStyle(color: AppTheme.neutralLightGray, fontSize: 12, fontWeight: FontWeight.w500)),
                        const Text(' • ', style: TextStyle(color: AppTheme.neutralLightGray)),
                        Text(salary, style: const TextStyle(color: AppTheme.primaryBlue, fontSize: 12, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (isApplied)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  appliedStatus,
                  style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w800, fontSize: 13),
                ),
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      elevation: 10,
                      shadowColor: AppTheme.primaryBlue.withOpacity(0.3),
                    ),
                    child: const Text('Apply Now', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 22),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
